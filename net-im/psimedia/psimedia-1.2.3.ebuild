# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="Psi/Psi+ plugin for voice/video calls"
HOMEPAGE="https://psi-im.org/"

if [[ ${PV} == 9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/psi-im/psimedia.git"
else
	SRC_URI="https://github.com/psi-im/psimedia/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
	KEYWORDS="~amd64"
fi

LICENSE="GPL-2"
SLOT="0"
IUSE="demo extras +psi X wayland"
REQUIRED_USE="|| ( demo psi ) extras? ( psi )"

BDEPEND="virtual/pkgconfig"
RDEPEND="
	dev-libs/glib:2
	dev-qt/qtbase:6[dbus,gui,widgets,X?]
	media-libs/gstreamer:1.0
	media-libs/gst-plugins-base:1.0
	media-libs/gst-plugins-good:1.0
	|| ( net-libs/libsrtp:2=[openssl] net-libs/libsrtp:2=[nss] )
	X? ( x11-libs/libX11 x11-libs/libXrandr )
	media-plugins/gst-plugins-jpeg:1.0
	media-plugins/gst-plugins-opus:1.0
	media-plugins/gst-plugins-v4l2:1.0
	media-plugins/gst-plugins-vpx:1.0
	X? ( media-plugins/gst-plugins-ximagesrc:1.0 )
	wayland? ( media-video/pipewire[gstreamer] sys-apps/xdg-desktop-portal )
	psi? ( >=net-im/psi-1.6_rc1:=[extras=] )
"
DEPEND="${RDEPEND}"

src_configure() {
	local mycmakeargs=(
		-DUSE_PSI=$(usex extras OFF ON)
		-DBUILD_DEMO=$(usex demo)
		-DBUILD_PSIPLUGIN=$(usex psi)
		-DPSIMEDIA_ENABLE_SRTP=ON
		-DPSIMEDIA_BUILD_TESTS=OFF
		-DCMAKE_DISABLE_FIND_PACKAGE_X11=$(usex X OFF ON)
		-DUSE_QT6=ON
		-DQT_DEFAULT_MAJOR_VERSION=6
		-DLIB_SUFFIX=$(get_libdir | sed 's/^lib//')
	)
	if use psi; then
		local name=$(usex extras psi-plus psi)
		mycmakeargs+=(
			-DPsiPluginsApi_DIR="${ESYSROOT}/usr/share/${name}/plugins"
			-DPsiPluginsApi_INCLUDE_DIR="${ESYSROOT}/usr/include/${name}/plugins"
			-DPLUGINS_INSTALL_PATH="${EPREFIX}/usr/$(get_libdir)/${name}/plugins"
		)
	fi
	cmake_src_configure
}
