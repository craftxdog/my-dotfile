local M = {}

local function hex_to_rgb(hex)
  local value = tonumber(hex:sub(2), 16)
  if not value then
    return nil
  end
  return bit.rshift(value, 16), bit.band(bit.rshift(value, 8), 0xff), bit.band(value, 0xff)
end

local function rgb_to_hsl(red, green, blue)
  red, green, blue = red / 255, green / 255, blue / 255
  local maximum, minimum = math.max(red, green, blue), math.min(red, green, blue)
  local lightness = (maximum + minimum) / 2
  if maximum == minimum then
    return 0, 0, lightness
  end

  local delta = maximum - minimum
  local saturation = lightness > 0.5 and delta / (2 - maximum - minimum) or delta / (maximum + minimum)
  local hue = maximum == red and (green - blue) / delta
    or maximum == green and (blue - red) / delta + 2
    or (red - green) / delta + 4
  if hue < 0 then
    hue = hue + 6
  end
  return hue / 6, saturation, lightness
end

function M.replace_hex_with_hsl()
  local line_number = vim.api.nvim_win_get_cursor(0)[1]
  local line = vim.api.nvim_buf_get_lines(0, line_number - 1, line_number, false)[1]
  line = line:gsub("#%x%x%x%x%x%x", function(hex)
    local red, green, blue = hex_to_rgb(hex)
    if not red then
      return hex
    end
    local hue, saturation, lightness = rgb_to_hsl(red, green, blue)
    return string.format(
      "hsl(%d, %d%%, %d%%)",
      math.floor(hue * 360 + 0.5),
      math.floor(saturation * 100 + 0.5),
      math.floor(lightness * 100 + 0.5)
    )
  end)
  vim.api.nvim_buf_set_lines(0, line_number - 1, line_number, false, { line })
end

return M
