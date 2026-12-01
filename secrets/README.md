# Secrets Management

This directory is the public wiring, not a password store. The `mysecrets` flake input points to a
separate private Git repository. It contains both age ciphertext **and** ordinary files imported
by Nix. A private Git remote restricts who can fetch the source; it does not make the Nix store a
safe place for plaintext credentials.

| Kind | Where the public configuration reads it |
| --- | --- |
| A system service's password or environment file | [`modules/`](modules/) declares `age.secrets` from `.age` files. For example, [Vaultwarden's declaration](modules/vaultwarden.nix) sets its owner and [the service](../modules/nixos/server/vaultwarden.nix) uses `config.age.secrets.vaultwarden-env.path`, not the contents. |
| A user's runtime secret | [`home/`](home/) imports the Home Manager agenix module. [OpenClaw](home/openclaw.nix) declares its encrypted JSON only when enabled. |
| Mail passwords | [The mail wiring](home/mail.nix) installs encrypted passage entries; [the mail programs](../home/tui/mail/) ask passage for passwords at runtime. |
| Build-time settings | [The output layer](../outputs/default.nix) merges private `vars` over public ones. Use this for configuration, not as a substitute for runtime decryption. |

## Adding or updating an agenix secret

1. In the **private** `nixos-secrets` checkout, add a recipient rule to `secrets.nix`. Its key is the
   ciphertext path relative to that checkout, e.g. `"example/service.env.age"`. Keep the recovery
   recipient and grant access only to hosts or users that need the file. This rule is for the
   agenix CLI, not a NixOS module.
2. From that checkout, edit the ciphertext with an authorized identity. For a system host identity:

   ```sh
   sudo agenix -e example/service.env.age -i /etc/ssh/ssh_host_ed25519_key
   ```

3. In this repository, declare the file in `secrets/modules/` or `secrets/home/`, behind the same
   switch as the consumer. Give the consumer access to the decrypted file, not an interpolated
   string containing its value.
4. Commit the private change. With the remote Git input, push the commit before updating the pin;
   with a local Git override, the commit must be available in the selected clone. Check the source
   and revision with `nix flake metadata`. Update **only** `mysecrets` (`just upp mysecrets` for the
   normal remote source), inspect `flake.lock`, then preview the affected host. Don't publish a
   lock pointing to a local `file://` checkout.

## Adding a recipient or diagnosing decryption

- For a new host, register its SSH **public** key (`/etc/ssh/ssh_host_ed25519_key.pub`) in the
  private rules. Don't copy the host's private key into a user's account: enroll a separate user
  identity for user-level agenix or passage entries when needed.
- Editing a recipient list does **not** change existing ciphertext. Rekey from a trusted machine
  that can decrypt the affected files; `agenix -r` is repository-wide, so review the resulting diff
  before updating the pin.
- If a rebuild still uses an old secret, first compare the locked input revision with the private
  commit. If decryption fails after reboot, check that the configured identity survived it: the
  [ROG](../hosts/rog-ga502/modules/impermanence.nix) and [MateBook](../hosts/matebook-gt14/modules/impermanence.nix)
  read their system identities from `/persistent/etc/ssh/`. Diagnose using paths, permissions and
  recipient **public** keys; there's no need to print the decrypted file.
