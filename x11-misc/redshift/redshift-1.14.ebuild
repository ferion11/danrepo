# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit autotools flag-o-matic systemd xdg-utils

DESCRIPTION="A screen color temperature adjusting software"
HOMEPAGE="https://github.com/ferion11/redshift"
SRC_URI="https://github.com/ferion11/redshift/archive/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="amd64 x86"
IUSE="geoclue gtk nls"

COMMON_DEPEND="
	>=dev-libs/wayland-1.20
	>=x11-libs/libX11-1.4
	x11-libs/libXxf86vm
	x11-libs/libxcb:=
	x11-libs/libdrm
	geoclue? ( dev-libs/glib:2 )
	gtk? (
		>=dev-libs/glib-2.52:2
		dev-libs/libayatana-appindicator
		>=x11-libs/gtk+-3.16:3
	)
"
RDEPEND="
	${COMMON_DEPEND}
	geoclue? ( app-misc/geoclue:2.0 )
"
DEPEND="${COMMON_DEPEND}"
# gettext is always needed by eautoreconf
BDEPEND="
	>=dev-util/intltool-0.50
	dev-util/wayland-scanner
	sys-devel/gettext
	virtual/pkgconfig
"

# NEWS and README are symlinks to the .md files
DOCS=( NEWS.md README.md README-colorramp redshift.conf.sample )

src_prepare() {
	default
	eautoreconf
}

src_configure() {
	# Fix compile for Clang (bug #732438)
	append-cflags -fPIE

	econf \
		$(use_enable nls) \
		--enable-drm \
		--enable-randr \
		--enable-vidmode \
		--enable-wayland \
		--disable-wingdi \
		\
		--disable-corelocation \
		$(use_enable geoclue geoclue2) \
		\
		$(use_enable gtk gui) \
		$(use_enable gtk appindicator) \
		--with-systemduserunitdir="$(systemd_get_userunitdir)" \
		--enable-apparmor \
		--disable-quartz \
		--disable-ubuntu
}

src_install() {
	emake DESTDIR="${D}" UPDATE_ICON_CACHE=/bin/true install
	einstalldocs

	if use gtk; then
		dosym redshift-gtk /usr/bin/gtk-redshift

		# https://bugs.gentoo.org/784281
		mv "${ED}"/usr/share/{appdata,metainfo}/ || die
	fi
}

pkg_postinst() {
	use gtk && xdg_icon_cache_update
}

pkg_postrm() {
	use gtk && xdg_icon_cache_update
}
