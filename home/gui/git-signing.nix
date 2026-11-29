{
  # Sign commits with the OpenPGP [S] subkey that lives on the CanoKey.
  #
  # Desktop layer only: on a server reached over SSH there is no card, so gpg
  # cannot reach the secret key and every commit would fail. Tags stay
  # lightweight on purpose — commit signing is all that is wanted here.
  programs.git = {
    signing.format = "openpgp";
    settings.commit.gpgSign = true;
  };
}
