# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit psi-plugin

DESCRIPTION="Psi plugin: Off-the-Record message encryption"
KEYWORDS="~amd64"

DEPEND+=" >=app-crypt/qca-3.3.0:3=[ssl]"
RDEPEND+=" >=app-crypt/qca-3.3.0:3=[ssl]"
