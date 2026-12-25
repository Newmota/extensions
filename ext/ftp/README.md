# ftp

FTP server for the file system: list, upload, download, rename and delete files and folders with a
common FTP client. The SD card is the folder `/sd` when Newmota has mounted it.

**FTP sends the user name, the password and all files in clear text.** Use it only in a network you
trust, with a password you use nowhere else, and stop it when you do not need it
(`Ext disable ftp`).

## Settings

There is no default password: without one the extension does not start and says so. Newmota does not
show scripts its `WebPassword`, so FTP has its own. Settings are saved at once in
`/_persist.json`, also in clear text. The line replaces all of them; a key left out takes its
default:

```text
Br import persist persist.ftp_settings={"password":"your password"} persist.save()
Ext start ftp
```

After a change, run `Ext stop ftp` first.

| Key | Default | Meaning |
| --- | --- | --- |
| `password` | none, required | `""` lets everybody in, as `WebPassword 0` does for the web page |
| `user` | `"newmota"` | user name |
| `port` | `21` | control port |
| `data_port` | `2020` | port of the data connections in passive mode |

After a wrong password the server waits one second before it takes the next command.

## Clients

| Client | Use |
| --- | --- |
| curl | `curl -u newmota:password ftp://<device>/`, upload with `-T file` |
| Python | `ftplib.FTP` |
| Command-line `ftp` | `ftp <device>`; use `binary`, and `passive` if the client does not start with it |
| FileZilla | Site Manager: "Only use plain FTP" and at most 1 simultaneous connection |

curl and `ftplib` have been checked against the server on a PC, the other clients have not. It has not
run on a device yet.

## Commands

`USER PASS QUIT NOOP SYST FEAT OPTS STAT`, `PWD CWD CDUP MKD RMD`, `LIST NLST MLSD MLST SIZE MDTM`,
`TYPE STRU MODE ALLO`, `PASV EPSV PORT EPRT`, `RETR STOR APPE REST ABOR`, `DELE RNFR RNTO`, and the
old `X` names such as `XPWD`. Everything else gets a 5xx reply.

- Passive and active mode. The server connects only to the client's own address, and accepts a data
  connection only from it.
- `LIST` and `NLST` take a file, a folder or a pattern with `*` and `?`, as `mget` sends it.
- `TYPE A` converts line ends and refuses files with NUL bytes. Binary is the default.
- An upload goes to `/.newmota/ftp.part` (`/sd/.newmota/ftp.part` on the card) and replaces the old
  file only when it is complete. `APPE` and `STOR` after `REST` write into the file itself.

## Limits

- One client at a time; another one gets `421`. No TLS.
- A folder with more than 128 entries, or 8 KB of names, cannot be listed (`451`). Its files can
  still be used by name.
- A folder, and a file written while the device had no time, has no date: `LIST` shows 1 January 1970,
  `MLSD` leaves the date out and `MDTM` answers `550`.
- `MLSD` and `MDTM` send UTC, calculated with the present time zone offset. Files from the other half
  of a year with daylight saving time are one hour off.
- Paths up to 191 bytes, files below 2 GB.
- Replacing a file needs room for the old and the new one.
- Newmota's own folder `/.newmota` is hidden and refused, as in the web file browser.
- A `.next` package is a file, not a folder.
- A transfer without progress ends after 20 seconds, a session without commands after 5 minutes.

## Required features

`USE_BERRY_EXTENSIONS`, `USE_BERRY_TCP` and `USE_BERRY_PERSIST`, all in the Standard and Extended
profiles. A client uses two of the script TCP connections (6 on ESP, 4 on other chips), the extension
up to two of the three listeners.

## Source

After [`network/ftp.be`](https://github.com/Staars/berry-examples/blob/main/network/ftp.be) by
Christian Baars, written for Tasmota; that repository states no licence. This version is rewritten for
Newmota and is GPLv3 like this repository. Differences:

- It asks for a password; the source accepts anybody by default, and otherwise `user` and `pass`,
  without refusing commands before the login. The password no longer appears in the log.
- Relative, absolute and `..` paths work in every command.
- An upload that fails is reported as failed and leaves the old file as it was.
- No MQTT messages.
