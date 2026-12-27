import std/os
import chronos/osdefs
import chronos/transports/osnet

proc tryBind(port: uint32): string =
  var address: Sockaddr_nl
  address.family = cushort(AF_NETLINK)
  address.pid = port
  let fd = osdefs.socket(AF_NETLINK, osdefs.SOCK_DGRAM, NETLINK_ROUTE)
  if fd == InvalidSocketHandle:
    return "socket failed: " & osErrorMsg(osLastError())
  if osdefs.bindSocket(fd, cast[ptr SockAddr](addr address),
                       SockLen(sizeof(Sockaddr_nl))) == 0:
    result = "ok"
  else:
    result = osErrorMsg(osLastError())
  discard osdefs.close(fd)

let pid = osdefs.getpid()
echo "pid=", pid, " | bind(port ID = pid): ", tryBind(uint32(pid)),
  " | bind(port ID = 0): ", tryBind(0),
  " | getInterfaces().len=", getInterfaces().len,
  " | getBestRoute(8.8.8.8).ifIndex=", getBestRoute(initTAddress("8.8.8.8:53")).ifIndex
