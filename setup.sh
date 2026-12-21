#!/bin/sh
# RouterOS one-command installer / updater for OpenWrt 25.12.
# Run on the router:  wget -qO- https://raw.githubusercontent.com/shuvomdj/routerOS-release/main/setup.sh | sh
# Everything is inside main() so a half-downloaded script never runs.

main() {
	BASE="${ROUTEROS_URL:-https://raw.githubusercontent.com/shuvomdj/routerOS-release/main}"
	PKG=/tmp/routeros.tar.gz
	SUM=/tmp/routeros.sha256

	[ -f /etc/openwrt_release ] || { echo "!! This is not an OpenWrt router."; exit 1; }
	[ "$(id -u)" = 0 ] || { echo "!! Run this as root."; exit 1; }

	echo ">> Downloading RouterOS"
	rm -f "$PKG" "$SUM"
	if ! wget -q -O "$PKG" "$BASE/routeros-router.tar.gz" || ! wget -q -O "$SUM" "$BASE/routeros-router.tar.gz.sha256"; then
		rm -f "$PKG" "$SUM"
		echo "!! Download failed. Check that the router has internet, then try again."
		exit 1
	fi

	want=$(cut -d' ' -f1 "$SUM")
	have=$(sha256sum "$PKG" | cut -d' ' -f1)
	if [ -z "$want" ] || [ "$want" != "$have" ]; then
		rm -f "$PKG" "$SUM"
		echo "!! The download is damaged (checksum mismatch). Nothing was changed. Try again."
		exit 1
	fi
	echo ">> Download verified"

	# keep the existing RouterOS settings (hotspot packages, payment numbers, ...)
	rm -f /tmp/orbit.keep
	[ ! -f /etc/config/orbit ] || cp /etc/config/orbit /tmp/orbit.keep
	tar -xzf "$PKG" -C / || { echo "!! Could not unpack the package."; rm -f "$PKG" "$SUM"; exit 1; }
	rm -f "$PKG" "$SUM"
	[ ! -f /tmp/orbit.keep ] || mv /tmp/orbit.keep /etc/config/orbit

	sh /usr/libexec/routeros-setup </dev/null
	ip=$(uci -q get network.lan.ipaddr | cut -d/ -f1)
	echo ">> Open http://${ip:-192.168.1.1}/ and press Ctrl+F5 if you see an old page."
}

main "$@"
