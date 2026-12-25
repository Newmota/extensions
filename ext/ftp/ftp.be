#@ extension:{"id":"ftp","version":2,"api":1,"class":"Ftp"}
#@ requires:USE_BERRY_TCP,USE_BERRY_PERSIST,USE_TIME
# FTP server for the device's file system, one client at a time.
# After network/ftp.be by Christian Baars, https://github.com/Staars/berry-examples (see README.md).

class Ftp
  static var CHUNK = 2880       # bytes per step: two TCP segments, the most one read returns
  static var STALL = 20000      # ms without progress that end a transfer
  static var IDLE = 300000      # ms without a command that end a session

  var user, password, port, data_port
  var server                    # control listener
  var hold                      # no command runs before this time, after a wrong password
  # The session; client is nil without one.
  var client, fast              # control connection and the fast loop that serves it
  var peer, ip                  # its remote and local address
  var line, out                 # received bytes without their command yet, replies not sent yet
  var name, auth, quit
  var last                      # time of the last command or progress
  var cwd, text, rest, from     # folder ("" is /), TYPE A, REST offset, RNFR path
  # The transfer; op is nil without one.
  var pasv, active, data        # data listener (PASV) or the client's port (PORT), data connection
  var op                        # its next step
  var file, buf, pos, cr        # open file, unsent data and the position in it, a CR held back
  var saving, part              # path of the file being received and its temporary name

  def init()
    import persist
    var settings = persist.find("ftp_settings", {})
    self.user = settings.find("user", "newmota")
    self.password = settings.find("password")
    self.port = settings.find("port", 21)
    self.data_port = settings.find("data_port", 2020)
    if self.password == nil
      raise "value_error", "set a password in persist.ftp_settings, see the README"
    end
    self.listen()
  end

  def unload()
    if self.client self.end_session() end
    if self.server self.server.close() end
  end

  # At boot the network may start after the extension, so every_second() tries again.
  def listen()
    try
      self.server = tcpserver(self.port)
      log(f"FTP: listening on port {self.port}", 2)
    except "network_error" as e, m
      if self.last == nil log(f"FTP: port {self.port} not open yet: {m}", 2) end
      self.last = 0             # logged once
    end
  end

  def every_second()
    if !self.server
      self.listen()
    elif self.client && newmota.millis() - self.last > self.IDLE
      self.client.write("421 Idle for too long\r\n")
      self.end_session()
    end
  end

  def every_50ms()
    while self.server && self.server.hasclient()
      var c = self.server.acceptasync()
      if self.client
        c.write("421 Another client is connected\r\n")
        c.close()
      else
        self.begin_session(c)
      end
    end
  end

  def begin_session(c)
    var info = c.info()
    self.client = c
    self.peer = info.find("remote_addr")
    self.ip = info.find("local_addr")
    self.line = ""
    self.out = "220 Newmota FTP\r\n"
    self.auth = false
    self.quit = false
    self.cwd = ""
    self.text = false
    self.rest = 0
    self.from = nil
    self.last = newmota.millis()
    self.fast = / -> self.loop()
    newmota.add_fast_loop(self.fast)
    log(f"FTP: {self.peer} connected", 2)
  end

  def end_session()
    newmota.remove_fast_loop(self.fast)
    self.fast = nil
    self.end_transfer()
    self.client.close()
    self.client = nil
    log(f"FTP: {self.peer} disconnected", 2)
    newmota.gc()
  end

  # Every failure ends the transfer, if any, with an error reply.
  def loop()
    try
      self.step()
    except .. as e, m
      log(f"FTP: {e}: {m}", 1)
      var code = e == "network_error" ? 425 : (self.saving && e == "io_error" ? 452 : 451)
      self.finish(f"{code} {m}")
    end
  end

  # One pass: at most one piece of a transfer and one command.
  def step()
    var c = self.client
    if size(self.line) < 512 self.line += c.read(512) end
    if !c.connected() return self.end_session() end
    if size(self.out) > 0
      self.out = self.out[c.write(self.out)..]
    elif self.quit
      return self.end_session()
    end
    # Taken at once: a client that connects and closes without data would be lost while waiting.
    if self.pasv && self.pasv.hasclient()
      var d = self.pasv.acceptasync()
      if d.info().find("remote_addr") == self.peer
        self.data = d
        self.pasv.close()
        self.pasv = nil
      else
        d.close()
      end
    end
    if self.op self.op() end
    if size(self.out) == 0 && !self.quit && (self.hold == nil || newmota.time_reached(self.hold))
      self.hold = nil
      self.next_command()
    end
  end

  def reply(s)
    self.out += s + "\r\n"
  end

  def next_command()
    import string
    var end_ = string.find(self.line, "\n")
    if end_ < 0
      if size(self.line) >= 512
        self.reply("500 Line too long")
        self.quit = true
      end
      return
    end
    var l = string.split(string.split(self.line, end_)[0], "\r", 1)[0]
    # Telnet codes, as command-line clients send them before ABOR.
    while string.byte(l) >= 0xF0 l = l[(string.byte(l) == 0xFF ? 2 : 1)..] end
    var words = string.split(l, " ", 1)
    var cmd = string.toupper(words[0])
    if self.op && cmd != "ABOR" return end     # waits for the end of the transfer
    self.line = self.line[end_ + 1..]
    self.last = newmota.millis()
    var arg = size(words) > 1 ? words[1] : ""
    log("FTP: " + cmd + " " + (cmd == "PASS" ? "****" : arg), 3)
    if !self.login_command(cmd, arg)
      if self.auth
        self.command(size(cmd) > 3 && cmd[0] == "X" ? cmd[1..] : cmd, arg)     # XPWD is PWD
      else
        self.reply("530 Log in first")
      end
    end
  end

  # Commands that need no login; returns false for any other.
  def login_command(cmd, arg)
    if cmd == "USER"
      self.name = arg
      self.auth = self.password == ""
      self.reply(self.auth ? "230 Logged in" : "331 Password required")
    elif cmd == "PASS"
      self.auth = self.password == "" || self.name == self.user && arg == self.password
      if self.auth
        self.reply("230 Logged in")
      else
        log(f"FTP: wrong login from {self.peer}", 2)
        self.hold = newmota.millis(1000)       # also for the next connection
        self.reply("530 Wrong user or password")
      end
    elif cmd == "QUIT"
      self.reply("221 Goodbye")
      self.quit = true
    elif cmd == "NOOP"
      self.reply("200 OK")
    elif cmd == "SYST"
      self.reply("215 UNIX Type: L8")
    elif cmd == "FEAT"
      self.reply("211-Features:\r\n EPSV\r\n MDTM\r\n MLST type*;size*;modify*;\r\n REST STREAM\r\n SIZE\r\n UTF8\r\n211 End")
    elif cmd == "AUTH"
      self.reply("502 No TLS")
    else
      return false
    end
    return true
  end

  def command(cmd, arg)
    import path
    import string
    var p = self.resolve(arg)
    var isdir = path.isdir(p)                  # nil: does not exist
    var from = self.from
    self.from = nil
    if cmd == "PWD"
      self.reply("257 " + self.quoted(self.cwd == "" ? "/" : self.cwd))
    elif cmd == "CWD" || cmd == "CDUP" || cmd == "CUP"
      if cmd != "CWD"
        p = self.resolve("..")
        isdir = true
      end
      if isdir self.cwd = p == "/" ? "" : p end
      self.reply(isdir ? "250 OK" : "550 No such folder")
    elif cmd == "TYPE"
      var t = string.toupper(arg)
      var known = t == "I" || t == "L 8" || t == "A" || t == "A N"
      if known self.text = t[0] == "A" end
      self.reply(known ? "200 OK" : "504 Only TYPE A and I")
    elif cmd == "MODE" || cmd == "STRU"
      self.reply(string.toupper(arg) == (cmd == "MODE" ? "S" : "F") ? "200 OK" : "504 Not supported")
    elif cmd == "OPTS"
      arg = string.toupper(arg)
      if string.startswith(arg, "UTF8")
        self.reply("200 OK")
      elif string.startswith(arg, "MLST")
        self.reply("200 MLST OPTS type;size;modify;")
      else
        self.reply("501 Unknown option")
      end
    elif cmd == "ALLO"
      self.reply("202 Not needed")
    elif cmd == "STAT" && arg == ""
      self.reply("211 Newmota FTP, logged in")
    elif cmd == "PASV" || cmd == "EPSV"
      self.passive(cmd, arg)
    elif cmd == "PORT" || cmd == "EPRT"
      self.set_active(cmd, arg)
    elif cmd == "ABOR"
      if self.op
        self.finish("426 Transfer aborted")
        self.reply("226 Aborted")
      else
        self.end_transfer()
        self.reply("225 No transfer")
      end
    elif cmd == "REST"
      self.rest = int(arg)
      self.reply(f"350 Restart at {self.rest}")
    elif cmd == "RETR"
      if isdir == false
        var offset = self.rest
        self.transfer(/ -> self.begin_send(p, offset))
      else
        self.finish("550 No such file")
      end
    elif cmd == "STOR" || cmd == "APPE"
      if isdir || !path.isdir(self.parent(p))
        self.finish("553 Not a file name in an existing folder")
      else
        # APPE and REST continue a file in place.
        var mode = cmd == "APPE" ? "a" : (self.rest > 0 ? "r+" : "w")
        var offset = self.rest
        self.transfer(/ -> self.begin_receive(p, mode, offset))
      end
    elif cmd == "LIST" || cmd == "NLST" || cmd == "MLSD"
      self.list(cmd, arg)
    elif cmd == "MLST"
      if isdir == nil
        self.reply("550 Not found")
      else
        self.reply(f"250-Listing\r\n {self.facts(p, isdir)}{p}\r\n250 End")
      end
    elif cmd == "SIZE"
      self.reply(isdir == false ? "213 " + str(self.size_of(p)) : "550 No such file")
    elif cmd == "MDTM"
      var t = self.modified(p)
      self.reply(t ? "213 " + t : "550 No file with a date")
    elif cmd == "DELE"
      self.reply(isdir == false && path.remove(p) ? "250 Deleted" : "550 Not deleted")
    elif cmd == "RMD"
      self.reply(path.rmdir(p) ? "250 Removed" : "550 Not removed; is the folder empty?")
    elif cmd == "MKD"
      self.reply(path.mkdir(p) ? f"257 {self.quoted(p)}" : "550 Not created")
    elif cmd == "RNFR"
      if isdir != nil self.from = p end
      self.reply(isdir != nil ? "350 Now RNTO" : "550 Not found")
    elif cmd == "RNTO"
      if from == nil
        self.reply("503 RNFR first")
      else
        # LittleFS would lose a folder that is moved into itself; /sd ignores the case.
        var inside = string.startswith(p, from + "/", string.startswith(from, "/sd/"))
        self.reply(!inside && path.rename(from, p) ? "250 Renamed" : "553 Not renamed")
      end
    else
      self.reply("502 Not implemented")
    end
    if cmd != "REST" && cmd != "PASV" && cmd != "EPSV" && cmd != "PORT" && cmd != "EPRT"
      self.rest = 0
    end
  end

  # The absolute path without "." and "..". Newmota's own folder, with the Wi-Fi password, is off
  # limits as in the web file browser: "" is no valid path, so every use of it fails.
  def resolve(arg)
    import string
    var parts = []
    for part : string.split(string.startswith(arg, "/") ? arg : self.cwd + "/" + arg, "/")
      if part == ".."
        if size(parts) > 0 parts.pop() end
      elif part != "" && part != "."
        if string.tolower(part) == ".newmota" return "" end
        parts.push(part)
      end
    end
    return "/" + parts.concat("/")
  end

  def parent(p)
    import string
    var parts = string.split(p, "/")
    parts.pop()
    return size(parts) == 1 ? "/" : parts.concat("/")
  end

  def quoted(p)
    import string
    return '"' + string.replace(p, '"', '""') + '"'
  end

  def size_of(p)
    var f = open(p)
    var n = f.size()
    f.close()
    return n
  end

  # Data connections

  def passive(cmd, arg)
    import string
    if string.toupper(arg) == "ALL" return self.reply("200 OK") end
    if cmd == "PASV" && string.find(self.ip, ":") >= 0 return self.reply("425 Use EPSV with IPv6") end
    self.end_transfer()
    self.pasv = tcpserver(self.data_port)
    if cmd == "EPSV"
      self.reply(f"229 Extended passive mode (|||{self.data_port}|)")
    else
      self.reply(f"227 Passive mode ({string.tr(self.ip, '.', ',')},{self.data_port / 256},{self.data_port % 256})")
    end
  end

  # Only to the client itself and to no service port, so nobody can aim the device at others.
  def set_active(cmd, arg)
    import string
    var addr, port = 0
    if cmd == "PORT"
      var n = string.split(arg, ",")
      if size(n) == 6
        addr = n[0..3].concat(".")
        port = int(n[4]) * 256 + int(n[5])
      end
    else
      var n = string.split(arg, "|")           # |1|192.168.1.2|50000|
      if size(n) == 5
        addr = n[2]
        port = int(n[3])
      end
    end
    self.end_transfer()
    if addr == self.peer && port >= 1024 && port <= 65535
      self.active = port
      self.reply("200 OK")
    else
      self.reply("501 Only a port of your own address")
    end
  end

  # Runs begin once the data connection is open; begin sets the next op.
  def transfer(begin)
    if self.active
      self.data = tcpclientasync()
      self.data.connect(self.peer, self.active)
    elif !self.pasv && !self.data
      return self.reply("425 PASV or PORT first")
    end
    self.op = / -> self.wait_data(begin)
  end

  def wait_data(begin)
    var open_ = self.active ? self.data.connected() : self.data != nil     # nil: still connecting
    if open_
      begin()
      self.reply("150 Data connection open")
    elif self.active && open_ == false || self.stalled()
      self.finish("425 No data connection")
    end
  end

  def stalled()
    return newmota.millis() - self.last > self.STALL
  end

  def finish(message)
    self.end_transfer()
    self.reply(message)
  end

  def end_transfer()
    if self.file self.file.close() end
    if self.data self.data.close() end
    if self.pasv self.pasv.close() end
    if self.part                               # an incomplete upload; the old file is untouched
      import path
      path.remove(self.part)
    end
    self.part = nil
    self.file = nil
    self.data = nil
    self.pasv = nil
    self.active = nil
    self.op = nil
    self.buf = nil
    self.saving = nil
    self.last = newmota.millis()
  end

  # Sending: next returns the next piece, empty at the end.

  def begin_send(p, offset)
    self.file = open(p)
    if offset > self.file.size() raise "value_error", "restart after the end of the file" end
    self.file.seek(offset)
    self.send(/ -> self.read_file())
  end

  def read_file()
    import string
    var d
    if self.text
      d = self.file.read(self.CHUNK / 2)
      d = self.convert(d, "\n", "\r\n")
    else
      d = self.file.readbytes(self.CHUNK)
    end
    # A failed read is empty too.
    if size(d) == 0 && self.file.tell() < self.file.size() raise "io_error", "read failed" end
    return d
  end

  def send(next)
    self.buf = ""
    self.pos = 0
    self.op = / -> self.send_step(next)
  end

  def send_step(next)
    if self.pos == size(self.buf)
      self.buf = next()
      self.pos = 0
      if size(self.buf) == 0 return self.finish("226 Done") end
    end
    var n = self.data.write(self.buf, self.pos)
    if n > 0
      self.pos += n
      self.last = newmota.millis()
    elif !self.data.connected() || self.stalled()
      self.finish("426 Data connection lost")
    end
  end

  # Receiving

  def begin_receive(p, mode, offset)
    self.saving = p
    if mode == "w"
      # As the web upload: into Newmota's folder on the same volume, then renamed.
      import path
      import string
      var folder = (string.startswith(p, "/sd/") ? "/sd" : "") + "/.newmota"
      path.mkdir(folder)
      self.part = folder + "/ftp.part"
    end
    self.file = open(self.part ? self.part : p, mode)
    if mode == "r+"
      if offset > self.file.size() raise "value_error", "restart after the end of the file" end
      self.file.seek(offset)
    end
    self.cr = ""
    self.op = / -> self.receive_step()
  end

  def receive_step()
    var whole = self.data.listening()          # false after a reset; read() may forget a closed one
    var d = self.text ? self.data.read(self.CHUNK) : self.data.readbytes(self.CHUNK)
    if size(d) > 0
      if self.text
        d = self.cr + d
        self.cr = d[-1..-1] == "\r" ? "\r" : ""                # may be half of a line end
        if self.cr != "" d = d[0..-2] end
        d = self.convert(d, "\r\n", "\n")
      end
      self.file.write(d)
      self.last = newmota.millis()
      return
    end
    if self.data.connected()
      if self.stalled() self.finish("426 Data connection stalled") end
    elif !whole
      self.finish("426 Data connection lost")
    else                                       # closed by the client: the end of the file
      if self.text self.file.write(self.cr) end
      # close() reports no error, so a full file system shows only in the size.
      import path
      var n = self.file.size()
      self.file.close()
      self.file = nil
      var saved = self.size_of(self.part ? self.part : self.saving) == n
      if saved && self.part
        saved = path.rename(self.part, self.saving)
        if saved self.part = nil end
      end
      self.finish(saved ? "226 Done" : "452 Not saved, file system full?")
    end
  end

  # Berry's replace() stops at a NUL byte, which no text has; the size shows it.
  def convert(d, a, b)
    import string
    var r = string.replace(d, a, b)
    if size(r) != size(d) + string.count(d, a) * (size(b) - size(a))
      raise "value_error", "not a text file, use binary mode"
    end
    return r
  end

  # Listings

  def list(cmd, arg)
    import path
    import string
    if cmd != "MLSD"
      while string.startswith(arg, "-")        # options as in "-la"
        var words = string.split(arg, " ", 1)
        arg = size(words) > 1 ? words[1] : ""
      end
    end
    var folder = self.resolve(arg)
    var names
    var prefix = ""                            # of NLST, so its names can be used as they are
    var isdir = path.isdir(folder)
    if isdir
      names = path.listdir(folder)
      if arg != "" prefix = string.endswith(arg, "/") ? arg : arg + "/" end
    elif cmd != "MLSD"
      var parts = string.split(folder, "/")
      var name = parts.pop()                   # a file or a pattern, as mget sends it
      if size(parts) > 0
        folder = self.parent(folder)
        if isdir == false
          names = [name]
        elif (string.find(name, "*") >= 0 || string.find(name, "?") >= 0) && path.isdir(folder)
          names = []
          for n : path.listdir(folder)
            if self.match(name, n) names.push(n) end
          end
        end
        var given = string.split(arg, "/")
        given.pop()
        if size(given) > 0 prefix = given.concat("/") + "/" end
      end
    end
    if names == nil return self.finish("550 Not found") end
    if folder == "/" folder = "" end
    self.transfer(/ -> self.send(self.listing(cmd, folder, names, prefix)))
  end

  # Returns a function for send() that gives a few entries at a time.
  def listing(cmd, folder, names, prefix)
    var i = 0
    return def ()
      var lines = []
      while i < size(names) && size(lines) < 4
        var n = names[i]
        i += 1
        if n == ".newmota" continue end
        lines.push((cmd == "NLST" ? prefix : self.entry(cmd, folder + "/" + n)) + n + "\r\n")
      end
      return lines.concat()
    end
  end

  def entry(cmd, p)
    import path
    var isdir = path.isdir(p)
    if cmd == "MLSD" return self.facts(p, isdir) end
    # As ls: the time for the last half year, else the year. Clients need a date to read the
    # line, so a folder or a file without one gets 1970.
    var t = path.last_modified(p)
    if t == nil t = 0 end
    var age = newmota.rtc("local") - t
    return format("%s 1 ftp ftp %10d %s ", isdir ? "drwxr-xr-x" : "-rw-r--r--",
                  isdir ? 0 : self.size_of(p),
                  newmota.strftime(t && age >= 0 && age < 15552000 ? "%b %d %H:%M" : "%b %d  %Y", t))
  end

  def facts(p, isdir)
    if isdir return "type=dir; " end
    var t = self.modified(p)
    return f"type=file;size={self.size_of(p)};" + (t ? f"modify={t};" : "") + " "
  end

  # The date in UTC, as MDTM and MLSD send it, with today's time zone offset; nil without one.
  def modified(p)
    import path
    var t = path.last_modified(p)
    return t == nil ? nil : newmota.strftime("%Y%m%d%H%M%S", t - newmota.rtc("timezone") * 60)
  end

  # Tests a name against a pattern with * and ?.
  def match(pattern, name)
    var i = 0, j = 0, star = -1, mark = 0
    while j < size(name)
      var c = i < size(pattern) ? pattern[i] : ""
      if c == "*"
        star = i
        mark = j
        i += 1
      elif c == "?" || c == name[j]
        i += 1
        j += 1
      elif star >= 0
        i = star + 1
        mark += 1
        j = mark
      else
        return false
      end
    end
    while i < size(pattern) && pattern[i] == "*" i += 1 end
    return i == size(pattern)
  end
end
