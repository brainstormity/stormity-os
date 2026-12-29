#!/usr/bin/python3 -I
# Moves the Wi-Fi setup made by the Debian installer to NetworkManager. The network name and password are read from
# /etc/network/interfaces on the tablet itself. Run as root, with wifi-rollback armed first (see README.md).
import os,re,subprocess as sp
t=open('/etc/network/interfaces').read()
g=lambda k: re.search(r'^\s*'+k+r'\s+(.*?)\s*$',t,re.M).group(1).strip('"')
ssid,psk=g('wpa-ssid'),g('wpa-psk')
iface=re.findall(r'^\s*iface\s+(\S+)',t[:t.index('wpa-ssid')],re.M)[-1]
esc=lambda s:s.replace('\\','\\\\')
p='/etc/NetworkManager/system-connections/tablet-wifi.nmconnection'
fd=os.open(p,os.O_WRONLY|os.O_CREAT|os.O_TRUNC,0o600)
os.write(fd,f"[connection]\nid=tablet-wifi\ntype=wifi\nautoconnect=true\n\n[wifi]\nmode=infrastructure\nssid={esc(ssid)}\n\n[wifi-security]\nkey-mgmt=wpa-psk\npsk={esc(psk)}\n\n[ipv4]\nmethod=auto\n\n[ipv6]\nmethod=auto\n".encode()); os.close(fd)
sp.run(['ifdown','--force',iface])
new=re.split(r'^# The primary network interface',t,flags=re.M)[0]
open('/etc/network/interfaces','w').write(new)
open('/etc/NetworkManager/conf.d/surface-wifi.conf','w').write("[connection]\nwifi.powersave=2\n")
sp.run(['systemctl','restart','NetworkManager']); 
import time; time.sleep(6)
sp.run(['nmcli','con','up','tablet-wifi'])
