# Run from the repository root in a host Berry VM. The network, the file system and newmota are
# stand-ins with the behaviour of Newmota's tcp, path and file APIs. No socket is opened.
import global
import introspect
import string

# File system: path -> bytes, or true for a folder
class Disk
  static var entries, full, opened, times
  static def reset()
    Disk.entries = {"/": true, "/.newmota": true, "/.newmota/settings": bytes("00")}
    Disk.full = false
    Disk.opened = 0
    Disk.times = {}
  end
  static def parent(p)
    var parts = string.split(p, "/")
    parts.pop()
    return size(parts) > 1 ? parts.concat("/") : "/"
  end
  static def isdir(p)
    var e = Disk.entries.find(p)
    return e == nil ? nil : e == true
  end
  static def exists(p) return Disk.entries.contains(p) end
  static def last_modified(p) return Disk.times.find(p) end
  static def listdir(p)
    var names = []
    for k : Disk.entries.keys()
      if k != "/" && Disk.parent(k) == p names.push(string.split(k, "/").pop()) end
    end
    if size(names) > 128 raise "value_error", "path.listdir capacity exceeded" end
    return names
  end
  static def mkdir(p)
    if p == "" || Disk.exists(p) || !Disk.isdir(Disk.parent(p)) return false end
    Disk.entries[p] = true
    return true
  end
  static def remove(p)
    if !Disk.exists(p) || p == "/" || Disk.isdir(p) && size(Disk.listdir(p)) > 0 return false end
    Disk.entries.remove(p)
    return true
  end
  static def rmdir(p) return Disk.isdir(p) == true && Disk.remove(p) end
  static def rename(a, b)
    if !Disk.exists(a) || b == "" || Disk.isdir(b) return false end
    Disk.entries[b] = Disk.entries[a]
    Disk.entries.remove(a)
    return true
  end
end
class File
  var data, at, mode
  def init(p, mode)
    self.mode = mode == nil ? "r" : mode
    if self.mode == "w"
      Disk.entries[p] = bytes()
    elif Disk.isdir(p) != false
      raise "io_error", "cannot open file '" + p + "'"
    end
    self.data = Disk.entries[p]
    self.at = self.mode == "a" ? size(self.data) : 0
    Disk.opened += 1
  end
  def size() return size(self.data) end
  def tell() return self.at end
  def seek(n) self.at = n end
  def readbytes(n)
    var d = self.data[self.at .. self.at + n - 1]
    self.at += size(d)
    return d
  end
  def read(n) return self.readbytes(n).asstring() end
  def write(d)
    if type(d) == "string" d = bytes().fromstring(d) end
    if Disk.full raise "io_error", "write failed" end
    self.data.resize(self.at)
    self.data .. d
    self.at += size(d)
  end
  def close() Disk.opened -= 1 end
end

# Network: a Socket is the device's end, the test uses rx, tx, eof and reset.
class Socket
  static var opened = 0, target
  var rx, tx, eof, reset, addr, room
  def init()
    self.rx = bytes()
    self.tx = bytes()
    self.addr = "10.0.0.2"
    self.room = 700                            # accepted by one write
    Socket.opened += 1
  end
  def connect(host, port) Socket.target = [host, port, self] return true end
  def connected() return size(self.rx) > 0 || !self.eof && !self.reset end
  def listening() return !self.reset && self.room > 0 end
  def readbytes(n)
    var d = self.rx[0 .. n - 1]
    self.rx = self.rx[n ..]
    return d
  end
  def read(n) return self.readbytes(n).asstring() end
  def write(d, offset)
    if type(d) == "string" d = bytes().fromstring(d) end
    if self.reset || self.eof || self.room == 0 return 0 end
    d = d[(offset == nil ? 0 : offset) ..]
    if size(d) > self.room d = d[0 .. self.room - 1] end
    self.tx .. d
    return size(d)
  end
  def info() return {"remote_addr": self.addr, "local_addr": "10.0.0.1"} end
  def close() Socket.opened -= 1 self.reset = true end
end
class Server
  static var ports = {}
  var port, waiting
  def init(port)
    if Server.ports.contains(port) raise "network_error", "Failed to open socket" end
    Server.ports[port] = self
    self.port = port
    self.waiting = []
  end
  def hasclient() return size(self.waiting) > 0 end
  def acceptasync() return self.waiting.pop(0) end
  def close() Server.ports.remove(self.port) end
end
class Host
  static var now = 0x7FFFFF00, loops = []      # millis() wraps during the test
  static def millis(d)
    var t = Host.now + (d == nil ? 0 : d)
    return t
  end
  static def time_reached(t) return Host.now - t >= 0 end
  static def add_fast_loop(f) Host.loops.push(f) end
  static def remove_fast_loop(f) Host.loops.remove(Host.loops.find(f)) end
  static def gc() end
  static var local = 1700000000
  static def rtc(k) return k == "local" ? Host.local : 60 end
  static def strftime(f, t) return string.replace(f, "%", "") + "@" + str(t) end
end
class Persistent
  static var settings
  static def find(k, d) return Persistent.settings == nil ? d : Persistent.settings end
end
var logged = []
Disk.reset()
global.newmota = Host
global.tcpserver = Server
global.tcpclientasync = Socket
global.open = File
global.log = def (s, level) logged.push(s) end
introspect.setmodule("path", Disk)
introspect.setmodule("persist", Persistent)
compile("ext/ftp/ftp.be", "file")()

# Without a password it does not start.
try
  global.Ftp()
  assert(false)
except "value_error"
end
assert(size(Server.ports) == 0)

Persistent.settings = {"user": "me", "password": "secret", "data_port": 2021}
var ftp = global.Ftp()

def run()
  for i : 0 .. 40
    Host.now += 5
    for f : Host.loops.copy() f() end
  end
end
def connect()
  var c = Socket()
  Server.ports[21].waiting.push(c)
  ftp.every_50ms()
  run()
  return c
end
def replies(c)
  run()
  var r = c.tx.asstring()
  c.tx = bytes()
  return r
end
def ask(c, line, expected)
  c.rx .. bytes().fromstring(line + "\r\n")
  var r = replies(c)
  if string.find(r, expected) != 0
    raise "assert_failed", line + ": " + r
  end
  return r
end
def login()
  var c = connect()
  assert(replies(c) == "220 Newmota FTP\r\n")
  ask(c, "USER me", "331 ")
  ask(c, "PASS secret", "230 ")
  return c
end
def data(c)
  assert(ask(c, "EPSV", "229 ") == "229 Extended passive mode (|||2021|)\r\n")
  var d = Socket()
  Server.ports[2021].waiting.push(d)
  return d
end
def upload(c, command, content)
  var d = data(c)
  ask(c, command, "150 ")
  d.rx .. bytes().fromstring(content)
  d.eof = true
  return replies(c)
end
def download(c, command)
  var d = data(c)
  c.rx .. bytes().fromstring(command + "\r\n")
  run()
  var r = replies(c)
  assert(string.find(r, "150 ") == 0 && string.find(r, "226 ") > 0, r)
  return d.tx.asstring()
end

# Login; the password is not logged
var c = connect()
replies(c)
ask(c, "PWD", "530 ")
ask(c, "AUTH TLS", "502 ")
ask(c, "USER me", "331 ")
ask(c, "PASS wrong", "530 ")
c.rx .. bytes().fromstring("NOOP\r\n")
for i : 1 .. 3 assert(replies(c) == "") end    # no command for a second
for i : 1 .. 3 run() end
assert(replies(c) == "200 OK\r\n")
ask(c, "PWD", "530 ")
ask(c, "USER me", "331 ")
ask(c, "PASS secret", "230 ")
for l : logged assert(string.find(l, "PASS wrong") < 0 && string.find(l, "secret") < 0) end

# Commands split and joined in any way
c.rx .. bytes().fromstring("NO")
assert(replies(c) == "")
c.rx .. bytes().fromstring("OP\r\nSYST\r\nPW")
assert(replies(c) == "200 OK\r\n215 UNIX Type: L8\r\n")
c.rx .. bytes().fromstring("D\n")
assert(replies(c) == '257 "/"\r\n')
ask(c, "NONSENSE", "502 ")
c.room = 3                                     # a reply sent in pieces
c.rx .. bytes().fromstring("NOOP\r\nSYST\r\n")
assert(replies(c) == "200 OK\r\n215 UNIX Type: L8\r\n")
c.room = 700

# A second client is refused
var other = connect()
assert(string.find(other.tx.asstring(), "421 ") == 0 && other.reset)

# Folders and paths
assert(ask(c, "MKD a b", "257 ") == '257 "/a b"\r\n')
ask(c, "MKD a b", "550 ")
ask(c, "CWD a b", "250 ")
ask(c, "MKD in\"ner", '257 "/a b/in""ner"')
ask(c, "CWD ../a b/./in\"ner/..", "250 ")
assert(ask(c, "PWD", "257 ") == '257 "/a b"\r\n')
ask(c, "CWD nope", "550 ")
ask(c, "CDUP", "250 ")
ask(c, "CWD ../..", "250 ")
ask(c, "PWD", '257 "/"')
ask(c, "RMD a b", "550 ")
ask(c, "RMD a b/in\"ner", "250 ")

# Newmota's own folder is off limits
for l : ["CWD .newmota", "DELE a b/../.NEWMOTA/settings", "SIZE /.newmota/settings", "RNFR /.newmota",
         "RETR .newmota/settings", "STOR .newmota/x", "MKD .newmota/x", "NLST .newmota"]
  ask(c, l, "55")
end

# Files: bytes, empty, larger than a piece, replaced, appended, resumed
assert(upload(c, "STOR a b/1.txt", "one\r\n\n") == "226 Done\r\n")
assert(download(c, "RETR /a b/1.txt") == "one\r\n\n")
assert(upload(c, "STOR empty", "") == "226 Done\r\n")
assert(download(c, "RETR empty") == "")
var long = "0123456789"
while size(long) < 9000 long += long end
assert(upload(c, "STOR long", long) == "226 Done\r\n")
assert(download(c, "RETR long") == long)
ask(c, "SIZE long", "213 " + str(size(long)))
assert(upload(c, "STOR long", "short") == "226 Done\r\n")
assert(upload(c, "APPE long", "+er") == "226 Done\r\n")
ask(c, "REST 5", "350 ")
assert(download(c, "RETR long") == "+er")
ask(c, "REST 6", "350 ")
assert(upload(c, "STOR long", "XY") == "226 Done\r\n")
assert(download(c, "RETR long") == "short+XY")
ask(c, "RETR nope", "550 ")
ask(c, "STOR no/file", "553 ")
ask(c, "STOR a b", "553 ")
ask(c, "RETR long", "425 ")                    # no PASV
assert(!Disk.exists("/.newmota/ftp.part") && Disk.opened == 0)

# TYPE A converts line ends, also one split between two reads
ask(c, "TYPE A", "200 ")
var d = data(c)
ask(c, "STOR text", "150 ")
d.rx .. bytes().fromstring("a\r")
run()
d.rx .. bytes().fromstring("\nb\rc\r\n\r")
d.eof = true
assert(replies(c) == "226 Done\r\n")
assert(Disk.entries["/text"].asstring() == "a\nb\rc\n\r")
assert(download(c, "RETR text") == "a\r\nb\rc\r\n\r")
ask(c, "TYPE I", "200 ")

# Listings
var names = string.split(download(c, "NLST"), "\r\n")
assert(size(names) == 5 && names.find(".newmota") == nil && names.find("a b") != nil)
assert(download(c, "NLST a b") == "a b/1.txt\r\n")
assert(download(c, "NLST /a b/*.tx?") == "/a b/1.txt\r\n")
assert(download(c, "LIST -la /a b") == "-rw-r--r-- 1 ftp ftp          6 b d  Y@0 1.txt\r\n")
assert(string.find(download(c, "LIST"), "drwxr-xr-x 1 ftp ftp          0 b d  Y@0 a b\r\n") >= 0)
assert(download(c, "MLSD a b") == "type=file;size=6; 1.txt\r\n")
ask(c, "MDTM a b/1.txt", "550 ")
Host.local = 5                                 # the device has no time yet
assert(download(c, "LIST a b") == "-rw-r--r-- 1 ftp ftp          6 b d  Y@0 1.txt\r\n")
Host.local = 1700000000
Disk.times["/a b/1.txt"] = 1699990000          # local time; MDTM and MLSD send UTC
assert(download(c, "LIST a b") == "-rw-r--r-- 1 ftp ftp          6 b d H:M@1699990000 1.txt\r\n")
assert(download(c, "MLSD a b") == "type=file;size=6;modify=YmdHMS@1699986400; 1.txt\r\n")
assert(ask(c, "MDTM a b/1.txt", "213 ") == "213 YmdHMS@1699986400\r\n")
Disk.times["/a b/1.txt"] = 1600000000          # older than half a year
assert(download(c, "LIST a b") == "-rw-r--r-- 1 ftp ftp          6 b d  Y@1600000000 1.txt\r\n")
ask(c, "MDTM a b", "550 ")
assert(ask(c, "MLST a b", "250-") == "250-Listing\r\n type=dir; /a b\r\n250 End\r\n")
ask(c, "NLST nope", "550 ")
ask(c, "MKD many", "257 ")
assert(download(c, "NLST many") == "")
for i : 0 .. 128 Disk.entries["/many/" + str(i)] = bytes() end
d = data(c)
ask(c, "NLST many", "451 path.listdir capacity exceeded")

# Rename and delete
ask(c, "RNTO x", "503 ")
ask(c, "RNFR a b", "350 ")
ask(c, "RNTO a b/c", "553 ")                   # into itself
ask(c, "RNFR text", "350 ")
ask(c, "RNTO a b/t", "250 ")
ask(c, "DELE a b/t", "250 ")
ask(c, "DELE a b", "550 ")

# A full file system keeps the old file
Disk.full = true
d = data(c)
ask(c, "STOR long", "150 ")
d.rx .. bytes().fromstring("new")
assert(replies(c) == "452 write failed\r\n" && d.reset)
Disk.full = false
assert(download(c, "RETR long") == "short+XY")

# Aborted, reset and stalled transfers; other commands wait for the end of a transfer
d = data(c)
ask(c, "STOR long", "150 ")
d.rx .. bytes().fromstring("new")
c.rx .. bytes().fromstring("NOOP\r\n")
assert(replies(c) == "")
d.reset = true
assert(replies(c) == "426 Data connection lost\r\n200 OK\r\n")
d = data(c)
d.room = 0
ask(c, "RETR long", "150 ")
c.rx .. bytes("FFF4FFF2") .. bytes().fromstring("ABOR\r\n")
assert(replies(c) == "426 Transfer aborted\r\n226 Aborted\r\n")
d = data(c)
ask(c, "STOR long", "150 ")
Host.now += 21000
assert(replies(c) == "426 Data connection stalled\r\n")
ask(c, "EPSV", "229 ")
ask(c, "RETR long", "")
Host.now += 21000
assert(replies(c) == "425 No data connection\r\n")
assert(download(c, "RETR long") == "short+XY")

# Data connections only from and to the client
ask(c, "PASV", "227 Passive mode (10,0,0,1,7,229)")
d = Socket()
d.addr = "10.0.0.3"
Server.ports[2021].waiting.push(d)
ask(c, "NLST", "")
assert(d.reset)
ask(c, "ABOR", "426 ")
ask(c, "PORT 10,0,0,3,20,1", "501 ")
ask(c, "PORT 10,0,0,2,0,22", "501 ")
ask(c, "PORT rubbish", "501 ")
ask(c, "EPRT |1|10.0.0.2|5121|", "200 ")
ask(c, "RETR long", "150 ")
assert(Socket.target[0 .. 1] == ["10.0.0.2", 5121] && Socket.target[2].tx.asstring() == "short+XY")

# A busy data port, a too long line, a lost client, idling
var busy = Server(2021)
ask(c, "PASV", "425 ")
busy.close()
c.rx .. bytes().fromstring(long)
assert(string.find(replies(c), "500 ") == 0 && c.reset && size(Host.loops) == 0)
c = login()
d = data(c)
ask(c, "STOR long", "150 ")
c.eof = true
run()
assert(d.reset && Disk.opened == 0 && size(Server.ports) == 1 && size(Host.loops) == 0)
c = login()
Host.now += 299000
ftp.every_second()
ask(c, "NOOP", "200 ")
Host.now += 301000
ftp.every_second()
assert(string.find(c.tx.asstring(), "421 ") == 0 && c.reset)
c = login()
assert(ask(c, "QUIT", "221 ") == "221 Goodbye\r\n" && c.reset)

# unload() in a transfer leaves nothing behind
c = login()
d = data(c)
ask(c, "STOR long", "150 ")
d.rx .. bytes().fromstring("new")
run()
ftp.unload()
assert(c.reset && d.reset && Disk.opened == 0 && size(Server.ports) == 0 && size(Host.loops) == 0)
assert(Disk.entries["/long"].asstring() == "short+XY" && !Disk.exists("/.newmota/ftp.part"))

# The network starts after the extension; an empty password lets everybody in
var early = Server(21)
Persistent.settings = {"password": ""}
ftp = global.Ftp()
ftp.every_second()
early.close()
ftp.every_second()
c = connect()
replies(c)
ask(c, "USER anyone", "230 ")
ftp.unload()
assert(size(Server.ports) == 0)
print("ftp: ok")
