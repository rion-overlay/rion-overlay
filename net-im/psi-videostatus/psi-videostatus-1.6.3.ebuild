# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit psi-plugin

DESCRIPTION="Psi plugin: Set status while watching video"
KEYWORDS="~amd64"

DEPEND+=" dev-qt/qtbase:6[dbus,X] x11-libs/libX11 x11-libs/libxcb"
RDEPEND+=" dev-qt/qtbase:6[dbus,X] x11-libs/libX11 x11-libs/libxcb"
