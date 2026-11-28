# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2
# AI disclosure: This ebuild was adapted with AI assistance, rebased on
# upstream gala-8.6.2-r2 (X USE flag and split mutter dependency).
# Fork-only: deliberately replaces upstream gala-8.6.2-r2 with the same
# revision number; exclude this file from upstream pull requests and keep it
# on the fork side of merge conflicts.

EAPI=8

PYTHON_COMPAT=( python3_{11..15} )
VALA_USE_DEPEND="vapigen"
inherit gnome2-utils meson python-any-r1 systemd vala xdg

DESCRIPTION="Pantheon window and compositing manager with lifecycle fixes"
HOMEPAGE="https://github.com/elementary/gala"
SRC_URI="https://github.com/elementary/gala/archive/${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"
IUSE="systemd test X"
RESTRICT="!test? ( test )"

RDEPEND="
	app-accessibility/at-spi2-core:2
	app-i18n/ibus
	dev-db/sqlite:3
	>=dev-libs/glib-2.78:2
	<dev-libs/granite-7:0=
	dev-libs/granite:7
	dev-libs/json-glib
	dev-libs/libgee:0.8
	dev-libs/wayland
	gnome-base/gnome-desktop:4=
	gnome-base/gsettings-desktop-schemas
	gui-libs/gtk:4
	gui-libs/libhandy:1
	media-libs/libcanberra
	x11-libs/cairo
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3
	x11-libs/libX11
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/pango
	X? (
		>=x11-wm/mutter-46:0=[X,wayland(+)]
		<x11-wm/mutter-50:0
	)
	!X? (
		>=x11-wm/mutter-50:0=
		<x11-wm/mutter-51:0
	)
	systemd? ( sys-apps/systemd )
"
DEPEND="${RDEPEND}
	test? ( media-libs/mesa[llvm] )
"
BDEPEND="
	$(vala_depend)
	dev-util/glib-utils
	dev-util/wayland-scanner
	sys-devel/gettext
	virtual/pkgconfig
	test? (
		${PYTHON_DEPS}
		sys-apps/dbus
		x11-base/xorg-server[xvfb]
	)
"

PATCHES=(
	"${FILESDIR}/${PN}-${PV}-01-6ea7c2be.patch"
	"${FILESDIR}/${PN}-${PV}-02-ea778569.patch"
	"${FILESDIR}/${PN}-${PV}-03-478963b3.patch"
	"${FILESDIR}/${PN}-${PV}-04-dc7174df.patch"
	"${FILESDIR}/${PN}-${PV}-05-5945fabd.patch"
	"${FILESDIR}/${PN}-${PV}-06-4064e115.patch"
	"${FILESDIR}/${PN}-${PV}-07-8d0b7dd9.patch"
	"${FILESDIR}/${PN}-${PV}-08-0a22f96f.patch"
	"${FILESDIR}/${PN}-${PV}-09-a47ee618.patch"
)

pkg_setup() {
	if use test; then
		python-any-r1_pkg_setup
	fi
}

src_prepare() {
	default
	vala_setup
	sed -i "s#find_program('vapigen',#find_program('${VAPIGEN}',#" meson.build || die
}

src_configure() {
	local emesonargs=(
		-Ddocumentation=false
		$(meson_use systemd)
		-Dsystemduserunitdir="$(systemd_get_userunitdir)"
		$(meson_use test tests)
	)
	meson_src_configure
}

src_test() {
	local test_runtime="${T}/runtime"
	mkdir -p "${test_runtime}" || die
	chmod 0700 "${test_runtime}" || die

	# Mutter must not share the desktop's display sockets or session services.
	unset DISPLAY WAYLAND_DISPLAY SESSION_MANAGER
	export XDG_RUNTIME_DIR="${test_runtime}"
	export GSETTINGS_BACKEND=memory GIO_USE_VFS=local
	export GDK_DEBUG=no-portals GTK_A11Y=none
	export IBUS_ADDRESS="unix:path=${test_runtime}/no-ibus"
	export LIBGL_ALWAYS_SOFTWARE=1 GALLIUM_DRIVER=llvmpipe LP_NUM_THREADS=1
	ulimit -c 0
	dbus-run-session -- meson test -C "${BUILD_DIR}" --no-rebuild \
		--num-processes 1 --print-errorlogs || die "Tests failed"
}

pkg_postinst() {
	xdg_pkg_postinst
	gnome2_schemas_update
}

pkg_postrm() {
	xdg_pkg_postrm
	gnome2_schemas_update
}
