#!/bin/sh
# RouterOS one-command uninstaller for OpenWrt.
# Run on the router:  wget -qO- https://raw.githubusercontent.com/shuvomdj/routerOS-release/main/uninstall.sh | sh
# LuCI keeps working. Your own internet, Wi-Fi and password settings are not touched.
# Everything is inside main() so a half-downloaded script never runs.

main() {
	[ -f /etc/openwrt_release ] || { echo "!! This is not an OpenWrt router."; exit 1; }
	[ "$(id -u)" = 0 ] || { echo "!! Run this as root."; exit 1; }

	# Installed as the routeros-ui .apk package: apk removes it and cleans up
	if command -v apk >/dev/null 2>&1 && apk info -e routeros-ui >/dev/null 2>&1; then
		echo '>> Removing the routeros-ui package'
		apk del routeros-ui 2>&1 | grep -v '^WARNING\|wget'
		rm -f /etc/apk/keys/routeros.pem
		echo '>> RouterOS removed. LuCI: http://192.168.1.1/'
		echo '>> (The web server restarts in a few seconds.)'
		return 0
	fi


	echo '>> Stopping the RouterOS background service'
	/etc/init.d/orbitd stop >/dev/null 2>&1
	/etc/init.d/orbitd disable >/dev/null 2>&1
	killall orbitd orbit-verify >/dev/null 2>&1
	nft delete table inet orbit >/dev/null 2>&1
	# backup internet: drop the preferred route used while on backup, and stop joining the backup Wi-Fi
	ip -4 route del default metric 1 >/dev/null 2>&1
	if [ -n "$(uci -q get wireless.orbit_wwan)" ] && [ "$(uci -q get wireless.orbit_wwan.disabled)" != "1" ]; then
		uci -q set wireless.orbit_wwan.disabled='1' && uci -q commit wireless && wifi reload >/dev/null 2>&1
	fi

	echo '>> Removing RouterOS files'
	rm -rf /www/routeros /www/orbit /www-hotspot /usr/sbin/orbitd /usr/sbin/orbit-verify /www/cgi-bin/mfs /etc/init.d/orbitd \
		/usr/share/rpcd/ucode/orbit /usr/share/rpcd/acl.d/orbit-ui.json /usr/share/ucode/orbit \
		/etc/config/orbit /etc/orbit /tmp/orbit /etc/uci-defaults/90-orbit-ui /etc/nlbwmon \
		/usr/libexec/routeros-setup /usr/libexec/redsyntax-setup

	echo '>> Restoring the LuCI start page'
	if [ -f /www/luci-redirect.html ]; then
		mv /www/luci-redirect.html /www/index.html
	elif grep -q '/routeros/\|/orbit/' /www/index.html 2>/dev/null; then
		cat > /www/index.html <<-'HTML'
	<!DOCTYPE html>
	<html><head><meta http-equiv="refresh" content="0; URL=cgi-bin/luci/" /></head>
	<body><a href="cgi-bin/luci/">LuCI - Lua Configuration Interface</a></body></html>
	HTML
	fi

	echo '>> Removing the old LuCI theme (if it was installed)'
	rm -rf /www/luci-static/redsyntax /www/luci-static/resources/menu-redsyntax.js \
		/usr/share/ucode/luci/template/themes/redsyntax /etc/uci-defaults/30_luci-theme-redsyntax
	uci -q delete luci.themes.RedSyntax
	case "$(uci -q get luci.main.mediaurlbase)" in
		*redsyntax*) uci -q set luci.main.mediaurlbase='/luci-static/bootstrap' ;;
	esac
	uci -q commit luci

	echo '>> Restoring the router name'
	hn="$(uci -q get system.@system[0].hostname)"
	if [ "$hn" = "RouterOS" ] || [ "$hn" = "RedSyntax" ]; then
		uci -q set system.@system[0].hostname='OpenWrt'
		uci -q commit system
		/etc/init.d/system reload >/dev/null 2>&1
	fi

	echo '>> Restoring nlbwmon (bandwidth counter) defaults'
	if [ "$(uci -q get nlbwmon.@nlbwmon[0].database_directory)" = "/etc/nlbwmon" ]; then
		uci -q set nlbwmon.@nlbwmon[0].database_directory='/var/lib/nlbwmon'
		uci -q commit nlbwmon
		/etc/init.d/nlbwmon restart >/dev/null 2>&1
	fi

	echo '>> Removing networks/rules RouterOS created'
	changed=''
	# Guest, VPN-LAN and hotspot networks. Removed only when RouterOS made them: they carry
	# orbit_owned=1, or (older versions) RouterOS's firewall zone orbit_<name> plus its own
	# empty bridge br-<name>. A network you created yourself is left alone.
	for n in guest wglan hotspot; do
		own=''
		[ "$(uci -q get network.$n.orbit_owned)" = 1 ] && own=1
		if [ -z "$own" ] && uci -q get firewall.orbit_$n >/dev/null &&
		   [ "$(uci -q get network.${n}_dev.name)" = "br-$n" ] && [ "$(uci -q get network.${n}_dev.bridge_empty)" = 1 ]; then
			own=1
		fi
		[ -n "$own" ] || continue
		uci -q delete network.$n; uci -q delete network.${n}_dev
		[ "$(uci -q get dhcp.$n.interface)" = "$n" ] && uci -q delete dhcp.$n
		changed="$changed network dhcp"
	done
	# WireGuard tunnel set up on the WireGuard VPN page
	if [ "$(uci -q get network.wg0.orbit_owned)" = 1 ] ||
	   { uci -q get firewall.orbit_vpn >/dev/null && uci -q get network.orbit_wg_route >/dev/null; }; then
		uci -q delete network.wg0; uci -q delete network.wg0_peer
		changed="$changed network"
	fi
	# Web server for the hotspot login page
	if [ "$(uci -q get uhttpd.hotspot.home)" = /www-hotspot ]; then
		uci -q delete uhttpd.hotspot && changed="$changed uhttpd"
	fi
	for cfg in wireless network firewall dhcp; do
		for s in $(uci -q show $cfg | sed -n "s/^$cfg\.\(orbit_[A-Za-z0-9_]*\)=.*/\1/p" | sort -u); do
			uci -q delete $cfg.$s && changed="$changed $cfg"
		done
	done
	# Device blocks made on the Devices page
	while s=$(uci -q show firewall | sed -n "s/^firewall\.\([^.]*\)\.name='orbit-block'$/\1/p" | head -n 1); [ -n "$s" ]; do
		uci -q delete firewall.$s || break; changed="$changed firewall"
	done
	# Older versions wrote macfilter='disable', which OpenWrt 25.12 rejects (the radio stays off)
	for s in $(uci -q show wireless | sed -n "s/^wireless\.\([^.]*\)\.macfilter='disable'$/\1/p"); do
		uci -q delete wireless.$s.macfilter && changed="$changed wireless"
	done
	for cfg in $(echo $changed | tr ' ' '\n' | sort -u); do uci -q commit $cfg; done

	echo '>> Restarting services'
	rm -f /tmp/luci-indexcache* >/dev/null 2>&1
	rm -rf /tmp/luci-modulecache >/dev/null 2>&1
	/etc/init.d/rpcd restart >/dev/null 2>&1
	/etc/init.d/uhttpd restart >/dev/null 2>&1
	case "$changed" in *firewall*) /etc/init.d/firewall reload >/dev/null 2>&1 ;; esac
	case "$changed" in *dhcp*) /etc/init.d/dnsmasq reload >/dev/null 2>&1 ;; esac
	case "$changed" in *network*|*wireless*) (sleep 2; /etc/init.d/network reload) >/dev/null 2>&1 & ;; esac

	rm -f /etc/apk/keys/routeros.pem
	echo '>> RouterOS removed. LuCI: http://192.168.1.1/'
}

main "$@"
