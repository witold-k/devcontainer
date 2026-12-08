#!/usr/bin/env bash
# Lua 5.1 + 5.4 and the LuaRocks modules from the original project.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

apt-get install -y --no-install-recommends \
  cmake make gcc g++ pkg-config luarocks \
  lua5.1 liblua5.1-0-dev lua5.4 liblua5.4-dev \
  libyaml-dev libgraphviz-dev libleveldb-dev libsqlite3-dev libssl-dev

# Do not rely on the system-wide default 'lua' symlink.
versions=(5.1 5.4)
rocks=(
  lsqlite3
  luasql-sqlite3
  luafilesystem
  luasystem
  luv
  path
  penlight
  toml
  lyaml
  lua-cjson
  etlua
  lua-resty-xxhash
  luaposix
)

install_rock() {
  local version="$1" rock="$2"
  shift 2
  printf 'Installing %s for Lua %s\n' "$rock" "$version"
  luarocks --lua-version="$version" install "$rock" "$@"
}

for version in "${versions[@]}"; do
  command -v "lua$version" >/dev/null || {
    echo "Lua $version executable not found" >&2; exit 1;
  }
  for rock in "${rocks[@]}"; do
    install_rock "$version" "$rock"
  done

  # The original project used an additional upstream LuaRocks repository
  # for xxhash. Prefer the standard repository; optionally enable the
  # historical source via LUA_XXHASH_FALLBACK=1.
  if ! install_rock "$version" xxhash; then
    if [[ "${LUA_XXHASH_FALLBACK:-0}" == 1 ]]; then
      install_rock "$version" xxhash --from=http://mah0x211.github.io/rocks/
    else
      echo "xxhash unavailable for Lua $version in default LuaRocks repositories." >&2
      echo "Set LUA_XXHASH_FALLBACK=1 to allow the legacy HTTP repository." >&2
      exit 1
    fi
  fi
done

for version in "${versions[@]}"; do
  "lua$version" -v
  luarocks --lua-version="$version" list
done
