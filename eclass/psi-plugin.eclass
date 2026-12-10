# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

# @ECLASS: psi-plugin.eclass
# @MAINTAINER:
# Rion <rion4ik@gmail.com>
# @SUPPORTED_EAPIS: 8
# @BLURB: Build one official Psi plugin against the installed SDK.
# @DESCRIPTION:
# Builds a single plugin from the official source tree using the installed
# Psi or Psi+ SDK, with matching branding and Qt major version.

inherit cmake

if [[ ${PV} == 9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/psi-im/plugins.git"
	EGIT_CHECKOUT_DIR="${WORKDIR}/plugins"
	S="${EGIT_CHECKOUT_DIR}"
else
	SRC_URI="https://github.com/psi-im/plugins/archive/refs/tags/${PV}.tar.gz -> psi-plugins-${PV}.tar.gz"
	S="${WORKDIR}/plugins-${PV}"
fi

HOMEPAGE="https://github.com/psi-im/plugins"
LICENSE="GPL-2"
SLOT="0"
IUSE="extras"
RDEPEND="
	>=net-im/psi-1.6_rc1:=[extras=]
	dev-qt/qtbase:6[gui,network,widgets,xml]
"
DEPEND="${RDEPEND}"

EXPORT_FUNCTIONS src_configure

psi-plugin_src_configure() {
	local name=$(usex extras psi-plus psi)
	local mycmakeargs=(
		-DBUILD_PLUGINS="${PN#psi-}plugin"
		-DBUILD_DEV_PLUGINS=OFF
		-DUSE_QT6=ON
		-DQT_DEFAULT_MAJOR_VERSION=6
		-DPSI_PLUS=$(usex extras)
		-DLIB_SUFFIX=$(get_libdir | sed 's/^lib//')
		-DMAIN_PROGRAM_NAME="${name}"
		-DPsiPluginsApi_DIR="${ESYSROOT}/usr/share/${name}/plugins"
		-DPsiPluginsApi_INCLUDE_DIR="${ESYSROOT}/usr/include/${name}/plugins"
		-DPLUGINS_INSTALL_PATH="${EPREFIX}/usr/$(get_libdir)/${name}/plugins"
		-DFETCHCONTENT_FULLY_DISCONNECTED=ON
	)
	cmake_src_configure
}
