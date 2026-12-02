local utils = {}

function utils.pad_percent(percent)
  -- Convert number to string with leading zero if < 10
  return string.format("%02d", percent)
end

-- `notify` is unused; kept so existing callers don't break.
function utils.update_volume(notify, awful, volume_widget)
  -- Read volume and mute state in one shell call so they can't come from
  -- two different sinks if the default switches in between.
  awful.spawn.easy_async_with_shell(
    "pactl get-sink-volume @DEFAULT_SINK@; pactl get-sink-mute @DEFAULT_SINK@",
    function(stdout)
      -- First "NN%" in the output is the front-left channel volume.
      local volume = tonumber(stdout:match("(%d+)%%"))
      if not volume then return end

      local muted = stdout:match("Mute: yes") ~= nil

      local text = utils.pad_percent(volume) .. "%"
      if muted then
        text = "<s>" .. text .. "</s>"
      end
      volume_widget.markup = text .. " "
    end
  )
end

return utils
