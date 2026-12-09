{ pkgs, ... }:

{

  home.packages = [
    (pkgs.writeShellApplication {
      name = "ts";
      # tmux and nvim come from programs.tmux / nixvim via PATH.
      text = ''
        usage() { echo "Usage: ts [-n|--name NAME] [-w|--windows COUNT]"; }
        die() { echo "ts: $*" >&2; exit 1; }

        session_name=$(basename "$PWD")
        extra_windows=1

        while [[ $# -gt 0 ]]; do
          case $1 in
            -n|--name)
              [[ -n "''${2:-}" ]] || die "$1 requires a name"
              session_name=$2
              shift 2
              ;;
            -w|--windows)
              [[ -n "''${2:-}" ]] || die "$1 requires a count"
              extra_windows=$2
              shift 2
              ;;
            -h|--help)
              usage
              exit 0
              ;;
            *)
              usage >&2
              exit 1
              ;;
          esac
        done

        # Strip leading dots (".dotfiles" -> "dotfiles") and replace characters
        # tmux treats as target separators.
        session_name=$(sed -e 's/^\.*//' -e 's/[.:]/_/g' <<< "$session_name")
        [[ -n $session_name ]] || die "session name is empty"

        [[ $extra_windows =~ ^[0-9]+$ ]] || die "window count must be a non-negative integer"
        extra_windows=$((10#$extra_windows))

        # "=name:" makes tmux match the session name exactly, not by prefix.
        target="=$session_name:"

        if ! tmux has-session -t "$target" 2>/dev/null; then
          tmux new-session -d -s "$session_name" -n nvim -c "$PWD"
          tmux send-keys -t "''${target}nvim" "nvim ." Enter
          for ((i = 0; i < extra_windows; i++)); do
            tmux new-window -d -t "$target" -c "$PWD"
          done
        fi

        if [[ -n ''${TMUX:-} ]]; then
          exec tmux switch-client -t "$target"
        else
          exec tmux attach-session -t "$target"
        fi
      '';
    })
  ];

}
