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
	<x11-wm/mutter-51:0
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

	# The former local mutter47.patch (Cogl.Color.from_string "#000" in place of
	# "black") is dropped: upstream shipped this PR without it. If the greeter
	# background renders wrong on mutter 50, restore that change first.
	# Upstream elementary/greeter PR #867 (merge 5678e1c8): mutter 50 / libmutter-18
	eapply "${FILESDIR}/mutter50-upstream-5678e1c8.patch"
}
