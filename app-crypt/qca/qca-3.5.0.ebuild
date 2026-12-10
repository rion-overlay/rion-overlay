# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake out-of-source-utils qt-utils

DESCRIPTION="Qt Cryptographic Architecture (QCA), Psi fork"
HOMEPAGE="https://github.com/psi-im/qca"
if [[ ${PV} == 9999 ]]; then
	inherit git-r3
	EGIT_MIN_CLONE_TYPE="single+tags"
	EGIT_REPO_URI="https://github.com/psi-im/qca.git"
else
	SRC_URI="https://github.com/psi-im/qca/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"
	KEYWORDS="~amd64"
fi

LICENSE="LGPL-2.1"
SLOT="3"
IUSE="botan debug doc examples gcrypt gpg logger nss pkcs11 sasl softstore +ssl test"

RESTRICT="!test? ( test )"

RDEPEND="
	dev-qt/qtbase:6=
	botan? ( dev-libs/botan:3= )
	gcrypt? ( dev-libs/libgcrypt:= )
	gpg? ( app-crypt/gnupg )
	nss? ( dev-libs/nss )
	pkcs11? (
		>=dev-libs/openssl-1.1:=
		dev-libs/pkcs11-helper:=
	)
	sasl? ( dev-libs/cyrus-sasl:2 )
	ssl? ( >=dev-libs/openssl-1.1:= )
"
DEPEND="${RDEPEND}
	test? ( dev-qt/qtbase:6[network] )
"
BDEPEND="
	virtual/pkgconfig
	doc? (
		app-text/doxygen[dot]
	)
"

qca_plugin_use() {
	echo -DWITH_${2:-$1}_PLUGIN=$(usex "$1")
}

src_configure() {
	if use debug; then
		CMAKE_BUILD_TYPE=Debug
	fi
	local mycmakeargs=(
		-DBUILD_WITH_QT6=ON
		-DBUILD_SHARED_LIBS=ON
		-DBUILD_OSSL_STATIC_PROVIDER=OFF
		-DBUILD_PLUGINS=none
		-DQCA_SUFFIX=qt6
		-DLIB_SUFFIX=$(get_libdir | sed 's/^lib//')
		-DQCA_FEATURE_INSTALL_DIR="${EPREFIX}$(qt_get_mkspecsdir 6)/features"
		$(qca_plugin_use botan)
		$(qca_plugin_use gcrypt)
		$(qca_plugin_use gpg gnupg)
		$(qca_plugin_use logger)
		$(qca_plugin_use nss)
		$(qca_plugin_use pkcs11)
		$(qca_plugin_use sasl cyrus-sasl)
		$(qca_plugin_use softstore)
		$(qca_plugin_use ssl ossl)
		-DBUILD_TESTS=$(usex test)
		-DBUILD_TOOLS=ON
	)
	[[ ${PV} != 9999 ]] && mycmakeargs+=( -DQCA_VERSION="${PV}" )
	cmake_src_configure
}

src_compile() {
	cmake_src_compile
	if use doc; then
		cmake_build doc
	fi
}

src_test() {
	local -x QCA_PLUGIN_PATH="${BUILD_DIR}/lib/qca3-qt6"
	cmake_src_test
}

src_install() {
	cmake_src_install

	if use doc; then
		run_in_build_dir dodoc -r apidocs/html
	fi

	if use examples; then
		dodoc -r "${S}"/examples
	fi
}
