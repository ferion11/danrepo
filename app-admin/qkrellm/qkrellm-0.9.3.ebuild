# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake xdg

DESCRIPTION="Lightweight Qt6 system monitor in the spirit of GKrellM"
HOMEPAGE="https://github.com/ferion11/qkrellm"
SRC_URI="https://github.com/ferion11/qkrellm/archive/v${PV}.tar.gz -> ${P}.tar.gz"
RESTRICT="primaryuri"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="amd64 x86"
IUSE="-cpufreq -examples -moon -ping -test -wayland"
RESTRICT="!test? ( test )"

DEPEND="
	dev-qt/qtbase:6[gui,widgets]
	wayland? (
		dev-libs/wayland
		kde-plasma/layer-shell-qt:6
	)
"
RDEPEND="${DEPEND}"
BDEPEND="wayland? ( virtual/pkgconfig )"

src_configure() {
	local mycmakeargs=(
		-DQKRELLM_BUILD_TESTS=$(usex test)
		-DQKRELLM_BUILD_TOOLS=OFF
		-DQKRELLM_USE_CCACHE=OFF
		-DQKRELLM_USE_MOLD=OFF
		# Plugins land in /usr/$(get_libdir)/qkrellm/plugins; none is loaded until it is
		# enabled in the configuration ([plugins] enabled=, or Preferences).
		-DQKRELLM_BUILD_PLUGINS=ON
		-DQKRELLM_PLUGIN_CPUFREQ=$(usex cpufreq)
		-DQKRELLM_PLUGIN_MOON=$(usex moon)
		-DQKRELLM_PLUGIN_PING=$(usex ping)
		-DQKRELLM_INSTALL_EXAMPLES=$(usex examples)
		-DQKRELLM_WAYLAND=$(usex wayland)
	)
	cmake_src_configure
}

src_test() {
	QT_QPA_PLATFORM=offscreen cmake_src_test
}
