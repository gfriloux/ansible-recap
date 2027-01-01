# ansible-recap

Little bash script to fetch final stats from an `ansible check`
result exported as `JSON`.  
It is intended to summarize changes/failures/unreachable errors
in batches and only notifies when one of thoses states are found.

Example output:
```
     Status    │ Host               │    Changes │   Failures │ Unreachable
  ─────────────┼────────────────────┼────────────┼────────────┼─────────────
       🟨      │ dev.app.client     │          6 │          0 │           0
       🟥      │ prod.app.client    │          0 │          1 │           0
       🟥      │ state.app.client   │          0 │          0 │           1
```

🟨 means changes, 🟥 means failures or unreachable hosts. Below the table,
each task that changed or failed is listed with its hosts and error message.

## Installation

### Nix

Add this repo as inputs:
```nix
ansible-recap = {
  url = "github:gfriloux/ansible-recap";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

Merge overlay into pkgs:
```
pkgs = import nixpkgs {
  inherit system;
  overlays = [ ansible-recap.overlays.default ];
};
```

You can now install using `pkgs.ansible-recap`.

### Other

Requires `bash`, `jq` and [`glow`](https://github.com/charmbracelet/glow)
in your `PATH`.

## Usage

Set this into `ansible.cfg`:
```ini
[defaults]
callback_result_format = json
stdout_callback = ansible.posix.json
```

You can now execute your `playbook`:
```
ansible-playbook --check -i hosts playbook.yml >result.json
```

And parse `result.json`:
```
ansible-recap result.json
```

Options: `--plain` prints raw Markdown instead of rendering with `glow`
(handy in CI or pipes; used automatically when `glow` is not installed), and `-` reads the JSON from stdin:
```
ansible-playbook --check -i hosts playbook.yml | ansible-recap --plain -
```

### Exit codes

| Code | Meaning |
|-----:|---------|
| 0 | nothing to report (no changes, failures or unreachable hosts) |
| 1 | something to report, summary printed |
| 2 | bad usage, unreadable file or not an ansible JSON result |

## Development

```
nix develop      # jq, glow, bats, shellcheck
nix flake check  # shellcheck + bats tests
```

## License

GPL-3.0-only, see [LICENSE](LICENSE).
