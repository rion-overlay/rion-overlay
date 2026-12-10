# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="JDNS is a simple DNS implementation library"
HOMEPAGE="https://github.com/psi-im/jdns"

if [[ ${PV} == 9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/psi-im/jdns.git"
else
	SRC_URI="https://github.com/psi-im/jdns/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
	KEYWORDS="~amd64 ~x86"
fi

LICENSE="MIT"
SLOT="0"
IUSE="+qt6 tools test"
RESTRICT="!test? ( test )"
REQUIRED_USE="test? ( qt6 )"

RDEPEND="qt6? ( dev-qt/qtbase:6[network] )"
DEPEND="${RDEPEND}
	test? ( dev-qt/qtbase:6[testlib] )
"

src_configure() {
	local mycmakeargs=(
		-DBUILD_SHARED_LIBS=ON
		-DBUILD_QJDNS=$(usex qt6)
		-DJDNS_QT_MAJOR_VERSION=6
		-DMULTI_QT=ON
		-DBUILD_JDNS_TOOL=$(usex tools)
		-DJDNS_ENABLE_INSTALL=ON
		-DJDNS_BUILD_TESTS=$(usex test)
	)
	cmake_src_configure
}
