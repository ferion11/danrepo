# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit meson systemd xdg

DESCRIPTION="Fast, lightweight Wayland terminal emulator with tabs (fork of foot)"
HOMEPAGE="https://github.com/ferion11/dfoot"
SRC_URI="https://github.com/ferion11/dfoot/archive/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="amd64 ~x86"
IUSE="+grapheme-clustering test utempter"
RESTRICT="!test? ( test )"

COMMON_DEPEND="
	dev-libs/wayland
	>=media-libs/fcft-3.3.1
	media-libs/fontconfig
	>=x11-libs/libxkbcommon-1.6.0
	x11-libs/pixman
	grapheme-clustering? (
		dev-libs/libutf8proc:=[-cjk]
		media-libs/fcft[harfbuzz]
	)
"
DEPEND="
	${COMMON_DEPEND}
	>=dev-libs/tllist-1.1.0
	>=dev-libs/wayland-protocols-1.41
"
# dfoot uses TERM=foot, and does not install a terminfo of its own
RDEPEND="
	${COMMON_DEPEND}
	|| (
		>=sys-libs/ncurses-6.3[-minimal]
		gui-terms/foot-terminfo
	)
	utempter? ( sys-libs/libutempter )
"
BDEPEND="
	app-text/scdoc
	dev-util/wayland-scanner
	virtual/pkgconfig
"

src_prepare() {
	default

	# adjust install dir
	sed -i "s/'doc', 'dfoot'/'doc', '${PF}'/" meson.build || die

	# do not install LICENSE file
	sed -i "s/'LICENSE', //" meson.build || die
}

src_configure() {
	local emesonargs=(
		-Ddocs=enabled
		-Dthemes=true
		-Dime=true
		-Dterminfo=disabled
		-Dsystemd-units-dir="$(systemd_get_userunitdir)"
		$(meson_feature grapheme-clustering)
		$(meson_use test tests)
		-Dutmp-backend=$(usex utempter libutempter none)
		-Dutmp-default-helper-path="/usr/$(get_libdir)/misc/utempter/utempter"
	)
	meson_src_configure
}

src_install() {
	meson_src_install

	exeinto /etc/user/init.d
	newexe "${FILESDIR}/dfoot.initd" dfoot
}
