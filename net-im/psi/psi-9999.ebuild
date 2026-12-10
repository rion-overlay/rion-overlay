# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

PLOCALES="be bg ca cs de el en eo es et fa fi fr he hu it ja kk mk nl pl pt_BR pt ru sk sl sq sr@latin sv sw uk ur_PK vi zh_CN zh_TW"
PLOCALE_BACKUP="en"

inherit cmake plocale xdg

DESCRIPTION="Qt XMPP client"
HOMEPAGE="https://psi-im.org"
PSI_RESOURCES_COMMIT="73c63cedb8ce88cbad3fd094ec21ca8945dc7f80"
if [[ ${PV} == 9999 ]]; then
	inherit git-r3
	EGIT_MIN_CLONE_TYPE="single+tags"
	EGIT_REPO_URI="https://github.com/psi-im/psi.git"
	EGIT_SUBMODULES=( 3rdparty/http-parser 3rdparty/qhttp 3rdparty/qite 3rdparty/qsourcehighlite )
else
	SRC_URI="https://github.com/psi-im/psi/releases/download/${PV}/psi-${PV}-all-in-one.tar.xz"
	S="${WORKDIR}/psi-${PV}-all-in-one"
	KEYWORDS="~amd64"
fi
SRC_URI+=" iconsets? (
	https://codeload.github.com/psi-im/resources/tar.gz/${PSI_RESOURCES_COMMIT} -> psi-resources-${PSI_RESOURCES_COMMIT}.tar.gz
)"

LICENSE="GPL-2 iconsets? ( all-rights-reserved )"
SLOT="0/${PV}"
IUSE="aspell dbus debug doc enchant extras +hunspell iconsets keyring X"
REQUIRED_USE="?? ( aspell enchant hunspell ) iconsets? ( extras )"
RESTRICT="test iconsets? ( bindist )"

BDEPEND="
	dev-qt/qttools:6[linguist]
	virtual/pkgconfig
	doc? ( app-text/doxygen )
"
RDEPEND="
	net-libs/http-parser:=
	>=net-libs/iris-1.6.6:=[omemo,sctp]
	>=app-crypt/qca-3.3.0:3=[ssl]
	net-libs/usrsctp:=
	sys-libs/zlib[minizip]
	dev-qt/qtbase:6[concurrent,dbus?,gui,icu,network,sql,sqlite,ssl,widgets,X?,xml]
	dev-qt/qtmultimedia:6
	dev-qt/qtsvg:6
	dev-qt/qtimageformats:6
	aspell? ( app-text/aspell )
	enchant? ( app-text/enchant:2 )
	hunspell? ( app-text/hunspell:= )
	keyring? ( dev-libs/qtkeychain:= )
	X? ( x11-libs/libX11 x11-libs/libxcb x11-libs/libXScrnSaver )
"
DEPEND="${RDEPEND}"

src_unpack() {
	default
	if [[ ${PV} == 9999 ]]; then
		git-r3_src_unpack
		(
			EGIT_REPO_URI="https://github.com/psi-im/psi-l10n.git"
			EGIT_CHECKOUT_DIR="${WORKDIR}/psi-l10n"
			EGIT_SUBMODULES=()
			unset EGIT_BRANCH EGIT_COMMIT
			git-r3_src_unpack
		) || die
		cp -a "${WORKDIR}/psi-l10n/translations" "${S}/" || die
	fi
}

src_prepare() {
	if use iconsets; then
		cp -a "${WORKDIR}/resources-${PSI_RESOURCES_COMMIT}/iconsets/." "${S}/iconsets/" || die
	fi
	remove_locale() {
		rm -f "${S}/translations/psi_${1}.ts" || die
	}
	plocale_for_each_disabled_locale remove_locale
	cmake_src_prepare
}

src_configure() {
	if use debug; then
		CMAKE_BUILD_TYPE=Debug
	fi
	local mycmakeargs=(
		-DPRODUCTION=$( [[ ${PV} == 9999 ]] && echo OFF || echo ON )
		-DUSE_CCACHE=OFF
		-DBUNDLED_KEYCHAIN=OFF
		-DENABLE_OMEMO=ON
		-DENABLE_AVCALL=ON
		-DUSE_ASPELL=$(usex aspell)
		-DUSE_ENCHANT=$(usex enchant)
		-DUSE_HUNSPELL=$(usex hunspell)
		-DUSE_DBUS=$(usex dbus)
		-DINSTALL_PLUGINS_SDK=ON
		-DUSE_KEYCHAIN=$(usex keyring)
		-DUSE_XSS=$(usex X)
		-DUSE_X11=$(usex X)
		-DPSI_PLUS=$(usex extras)
		-DVERBOSE_PROGRAM_NAME=ON
		-DBUNDLED_IRIS=OFF
		-DBUILD_PSIMEDIA=OFF
		-DBUILD_PLUGINS=NONE
		-DENABLE_PLUGINS=OFF
		-DPSI_FETCH_MISSING_SOURCES=OFF
		-DFETCHCONTENT_FULLY_DISCONNECTED=ON
		-DBUILD_TESTING=OFF
		-DUSE_QT6=ON
		-DQT_DEFAULT_MAJOR_VERSION=6
		-DLIB_SUFFIX=$(get_libdir | sed 's/^lib//')
	)
	cmake_src_configure
}

src_compile() {
	cmake_src_compile
	if use doc; then
		emake -C doc api_public
	fi
}

src_install() {
	cmake_src_install
	local name=$(usex extras psi-plus psi)
	rm -f "${ED}/usr/share/${name}/"{COPYING,README.html} || die
	dodoc README.html
	newdoc iconsets/roster/README README.roster
	newdoc iconsets/system/README README.system
	newdoc certs/README README.certs
	if use doc; then
		HTML_DOCS=( "${S}/doc/api/public/." )
	fi
	einstalldocs
}
