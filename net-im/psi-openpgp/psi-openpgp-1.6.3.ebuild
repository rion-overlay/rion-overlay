# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit psi-plugin

DESCRIPTION="Psi plugin: OpenPGP encryption and key management"
KEYWORDS="~amd64"

RDEPEND+=" app-crypt/gnupg"
