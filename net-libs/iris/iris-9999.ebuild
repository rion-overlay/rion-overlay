# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="XMPP network library used by Psi and AnyKeep"
HOMEPAGE="https://github.com/psi-im/iris"
if [[ ${PV} == 9999 ]]; then
	inherit git-r3
	EGIT_MIN_CLONE_TYPE="single+tags"
	EGIT_REPO_URI="https://github.com/psi-im/iris.git"
else
	SRC_URI="https://github.com/psi-im/iris/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
	KEYWORDS="~amd64"
fi

LICENSE="LGPL-2.1"
SLOT="0"
IUSE="+omemo +sctp"

RDEPEND="
	>=app-crypt/qca-3.0.11:3=[ssl]
	dev-qt/qtbase:6[gui,network,xml]
	>=net-libs/jdns-3.1.4:=[qt6]
	sys-libs/zlib
	omemo? ( >=net-libs/libomemo-c-0.5.1:= )
	sctp? ( net-libs/usrsctp:= )
"
DEPEND="${RDEPEND}"
BDEPEND="
	omemo? ( virtual/pkgconfig )
"

src_configure() {
	local mycmakeargs=(
		-DBUILD_SHARED_LIBS=ON
		-DUSE_QT6=ON
		-DQT_DEFAULT_MAJOR_VERSION=6
		-DIRIS_ENABLE_INSTALL=ON
		-DIRIS_BUILD_TOOLS=OFF
		-DIRIS_BUILD_TESTS=OFF
		-DIRIS_ENABLE_JDNS=ON
		-DIRIS_SYSTEM_JDNS=ON
		-DFETCHCONTENT_FULLY_DISCONNECTED=ON
		-DIRIS_BUNDLED_QCA=OFF
		-DIRIS_SYSTEM_QCA=3
		-DIRIS_ENABLE_OMEMO=$(usex omemo)
		-DIRIS_BUNDLED_OMEMO_C=OFF
		-DIRIS_ENABLE_JINGLE_SCTP=$(usex sctp)
		-DIRIS_BUNDLED_USRSCTP=OFF
	)
	[[ ${PV} != 9999 ]] && mycmakeargs+=( -DIRIS_VERSION="${PV}" )
	cmake_src_configure
}
