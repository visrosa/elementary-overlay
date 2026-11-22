# Copyright 2021 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2
# AI disclosure: This ebuild was adapted with AI assistance.
# Fork-only: exclude this file from upstream pull requests.

EAPI=8

inherit gnome2 meson vala

DESCRIPTION="LightDM Greeter for Pantheon"
HOMEPAGE="https://github.com/elementary/greeter"
SRC_URI="https://github.com/elementary/greeter/archive/${PV}.tar.gz -> ${P}.tar.gz"

S="${WORKDIR}/greeter-${PV}"

LICENSE="GPL-3"
SLOT="0"
KEYWORDS="amd64"

# mutter < 50: mutter 50 dropped X11 mode. LightDM still starts an X server,
# so the greeter compositor fails with EBUSY on the GPU ("No GPUs found").
# Upstream elementary/greeter PR #867 only adds build support. Lift this
# once the greeter runs on mutter 50 under LightDM.
RDEPEND="
	dev-libs/glib:2
	<dev-libs/granite-7:0
	dev-libs/libgee:0.8
	gui-libs/libhandy:1
	sys-apps/accountsservice
	gnome-base/gnome-desktop:3
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3
	x11-misc/lightdm[introspection,vala]
	>=x11-wm/mutter-46:0=
	<x11-wm/mutter-50:0
"
DEPEND="${RDEPEND}"
BDEPEND="
	$(vala_depend)
	sys-devel/gettext
	dev-util/wayland-scanner
	virtual/pkgconfig
"

src_prepare() {
	eapply_user
	vala_setup

	eapply "${FILESDIR}/mutter47.patch"
}
