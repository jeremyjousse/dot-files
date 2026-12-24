if command -v fnox >/dev/null 2>&1; then
  _fnox_cfg=""
  if [[ -f "$HOME/.config/fnox/fnox-professional.toml" ]]; then
    _fnox_cfg="$HOME/.config/fnox/fnox-professional.toml"
  elif [[ -f "$HOME/.config/fnox/config.toml" ]]; then
    _fnox_cfg="$HOME/.config/fnox/config.toml"
  fi

  if [[ -n "$_fnox_cfg" ]]; then
    if _fnox_out="$(fnox export -c "$_fnox_cfg" -f shell --all 2>/dev/null)" && [[ -n "$_fnox_out" ]]; then
      eval "$_fnox_out"
    fi
    unset _fnox_out
  fi
  unset _fnox_cfg
fi
