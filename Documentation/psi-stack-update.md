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

Audit follow-up: use the parent directory for QCA_PLUGIN_PATH (QCA adds
crypto itself), honor Gentoo's library directory for QCA and installed
plugin SDK paths, fetch reachable release tags in version-sensitive live
packages, follow the live MatterLeast source's Qite pin, declare the missing
GStreamer video factories, require SRTP with an AES-GCM-capable crypto
backend, and keep Psi+ branding consistent across the meta package.

Additional review: document plugin USE flags, restore the ICU requirement and
Albanian locale in Psi, make debug flags effective, and make X11 and Wayland
capture dependencies explicit rather than autodetecting undeclared libraries.
