# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

MESON_MIN_VER="1.3"

inherit meson optfeature

DESCRIPTION="Wayland compositor that works the way Fluxbox does"
HOMEPAGE="https://github.com/ferion11/fluxland"
SRC_URI="https://github.com/ferion11/fluxland/archive/v${PV}.tar.gz -> ${P}.tar.gz"

# CC-*: some of the bundled styles
LICENSE="MIT CC-BY-NC-SA-1.0 CC-BY-SA-3.0"
SLOT="0"
KEYWORDS="~amd64 ~x86"
IUSE="accessibility elogind gdk-pixbuf libei systemd test X"
# The system tray and the AT-SPI bridge use sd-bus, from elogind or systemd
REQUIRED_USE="
	?? ( elogind systemd )
	accessibility? ( || ( elogind systemd ) )
	libei? ( X )
"
RESTRICT="!test? ( test )"

COMMON_DEPEND="
	dev-libs/glib:2
	>=dev-libs/libinput-1.19.0:=
	>=dev-libs/wayland-1.24.0
	>=gui-libs/wlroots-0.20.0:0.20[X?,drm,libinput]
	x11-libs/cairo
	x11-libs/libdrm
	x11-libs/libxkbcommon
	x11-libs/pango
	>=x11-libs/pixman-0.46.0
	elogind? ( sys-auth/elogind )
	gdk-pixbuf? ( >=x11-libs/gdk-pixbuf-2.36.0:2 )
	libei? ( dev-libs/libei )
	systemd? ( sys-apps/systemd:= )
	X? (
		x11-libs/libxcb:=
		x11-libs/xcb-util-wm
	)
"
RDEPEND="
	${COMMON_DEPEND}
	X? ( x11-base/xwayland[libei?] )
"
DEPEND="
	${COMMON_DEPEND}
	>=dev-libs/wayland-protocols-1.47
"
BDEPEND="
	dev-util/wayland-scanner
	sys-devel/gettext
	virtual/pkgconfig
"

DOCS=(
	CHANGELOG.md
	README.md
	docs/COMPATIBILITY.md
	docs/MIGRATING.md
	docs/QUICKSTART.md
	docs/SCREEN_RECORDING.md
	docs/STYLES.md
)

src_prepare() {
	default

	# sd-bus is looked up automatically, with no option to turn it off:
	# keep only the provider that was asked for
	local lib
	for lib in systemd elogind; do
		grep -q "dependency('lib${lib}', required: false)" meson.build ||
			die "lib${lib} lookup not found in meson.build"
		if ! use ${lib}; then
			sed -i -e "s/dependency('lib${lib}', required: false)/dependency('', required: false)/" \
				meson.build || die
		fi
	done

	# This test checks the stubs used without AT-SPI, and doesn't build with it
	sed -i -e "/files('test_atspi_bridge.c'/a c_args: ['-UWM_HAS_ATSPI']," \
		tests/meson.build || die
}

src_configure() {
	local emesonargs=(
		$(meson_feature X xwayland)
		$(meson_feature gdk-pixbuf pixbuf)
		$(meson_feature libei)
		$(meson_use accessibility atspi)
	)
	meson_src_configure
}

src_test() {
	# The integration tests start the whole compositor
	meson_src_test --no-suite integration
}

pkg_postinst() {
	optfeature "the default terminal" gui-terms/foot
	optfeature "the wallpaper set by the example startup file" gui-apps/swaybg
	optfeature "screen sharing and screenshots in programs" gui-libs/xdg-desktop-portal-wlr
	optfeature "file chooser and other desktop portals" sys-apps/xdg-desktop-portal-gtk
	optfeature "screenshots" "gui-apps/grim gui-apps/slurp"
	optfeature "clipboard on the command line" gui-apps/wl-clipboard
	optfeature "screen locking" gui-apps/swaylock
}
