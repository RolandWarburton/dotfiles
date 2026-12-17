count_lines() {
  find "$1" -type f -exec cat {} + | wc -l
}

dockersh() {
  if [ $# -eq 0 ]; then
    echo "Usage: dockersh <container_name>"
    return 1
  fi

  local container_name="$1"
  docker exec -it "$container_name" /bin/bash
}

docker_find_container_name() {
  docker ps -a --filter "name=$1" --format "{{.Names}}"
}

# toggle whether plugging in a phone starts adb-usb.service.
# udev starts the service directly, so it has to be masked rather than disabled.
adb_toggle_usb_service() {
  local unit="adb-usb.service"
  case "$(systemctl --user is-enabled "$unit" 2>/dev/null)" in
    masked)
      systemctl --user --quiet unmask "$unit" && echo "$unit: on"
      ;;
    ""|not-found)
      echo "$unit is not installed (see the android-sdk role in ansible-configs)" >&2
      return 1
      ;;
    *)
      systemctl --user --quiet mask "$unit" && echo "$unit: off"
      ;;
  esac
}
