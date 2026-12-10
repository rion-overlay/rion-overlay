# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DESCRIPTION="Meta package for net-im/psi plugins"
HOMEPAGE="https://github.com/psi-im/plugins"
LICENSE="GPL-2"
SLOT="0"
if [[ ${PV} != 9999 ]]; then
	KEYWORDS="~amd64"
fi
IUSE="extras attention autoreply battleshipgame birthdayreminder chess cleaner clientswitcher conferencelogger contentdownloader enummessages extendedmenu extendedoptions gomokugame historykeeper image imagepreview jabberdisk messagefilter openpgp otr pepchangenotify qipxstatuses skins stopspam storagenotes translate videostatus watcher"
RDEPEND=""
for plugin in ${IUSE}; do
	[[ ${plugin} == extras ]] && continue
	RDEPEND+=" ${plugin}? ( ~net-im/psi-${plugin}-${PV}[extras=] )"
done
