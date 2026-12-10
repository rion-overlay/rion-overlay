# Psi and MatterLeast package refresh

Release versions: MatterLeast 3.0, Psi 1.6_rc1, JDNS 3.1.4, Iris 1.6.6,
QCA 3.5.0, PsiMedia 1.2.3, official plugins 1.6.3. Each also has a
9999 package. Release Psi uses the upstream all-in-one archive; live Psi
uses upstream submodules and the translation repository. External Iris,
JDNS, QCA and QtKeychain are used instead of downloading them in configure.

The two obsolete plugin packages (Juick and Screenshot) are removed because
their directories are absent from both the current release and master.
Battleship and Skins are available separately and through the meta package.

Thin Manifests were generated from downloaded upstream distfiles using
BLAKE2B and SHA512. The update also passed Bash syntax checks. Full Gentoo
verification remains necessary: run pkgcheck scan, emerge --pretend for
release and live configurations, and build/test the selected packages.
