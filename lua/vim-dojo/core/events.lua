-- vim-dojo/core/events.lua
-- Pub/sub event system for cross-module communication

local M = {}

-- Event subscribers storage
-- Structure: { event_name = { callback1, callback2, ... } }
local subscribers = {}

-- Event history for debugging
local history = {}
local MAX_HISTORY = 50

--- Subscribe to an event
---@param event string Event name
---@param callback function Callback function(data)
---@return function Unsubscribe function
function M.on(event, callback)
  if type(callback) ~= "function" then
    error("Event callback must be a function")
  end

  subscribers[event] = subscribers[event] or {}
  table.insert(subscribers[event], callback)

  -- Return unsubscribe function
  return function()
    M.off(event, callback)
  end
end

--- Subscribe to an event (fires only once)
---@param event string Event name
---@param callback function Callback function(data)
function M.once(event, callback)
  local unsubscribe
  unsubscribe = M.on(event, function(data)
    unsubscribe()
    callback(data)
  end)
end

--- Unsubscribe from an event
---@param event string Event name
---@param callback function The callback to remove
function M.off(event, callback)
  if not subscribers[event] then
    return
  end

  for i, cb in ipairs(subscribers[event]) do
    if cb == callback then
      table.remove(subscribers[event], i)
      return
    end
  end
end

--- Emit an event
---@param event string Event name
---@param data any Data to pass to subscribers
function M.emit(event, data)
  -- Record in history
  table.insert(history, {
    event = event,
    data = data,
    time = vim.loop.now(),
  })
  if #history > MAX_HISTORY then
    table.remove(history, 1)
  end

  -- Call subscribers
  if subscribers[event] then
    for _, callback in ipairs(subscribers[event]) do
      -- Use pcall to prevent one bad subscriber from breaking others
      local ok, err = pcall(callback, data)
      if not ok then
        vim.notify(
          string.format("[vim-dojo] Event handler error for '%s': %s", event, err),
          vim.log.levels.ERROR
        )
      end
    end
  end
end

--- Clear all subscribers for an event (or all events)
---@param event string|nil Event name (nil clears all)
function M.clear(event)
  if event then
    subscribers[event] = nil
  else
    subscribers = {}
  end
end

--- Get subscriber count for an event
---@param event string Event name
---@return number
function M.count(event)
  if not subscribers[event] then
    return 0
  end
  return #subscribers[event]
end

--- Get event history (for debugging)
---@return table[]
function M.get_history()
  return vim.deepcopy(history)
end

--- Clear event history
function M.clear_history()
  history = {}
end

-- Standard event names (for documentation/autocomplete)
M.events = {
  -- Game lifecycle
  GAME_START = "game:start",
  GAME_END = "game:end",
  ROUND_START = "round:start",
  ROUND_END = "round:end",
  ROUND_WIN = "round:win",
  ROUND_LOSE = "round:lose",
  ROUND_TIMEOUT = "round:timeout",

  -- State changes
  STATE_CHANGE = "state:change",

  -- UI events
  WINDOW_OPEN = "window:open",
  WINDOW_CLOSE = "window:close",
  MENU_SELECT = "menu:select",

  -- Progress events
  STATS_UPDATE = "stats:update",
  LEVEL_UP = "level:up",
  LEVEL_DOWN = "level:down",

  -- Timer events
  TIMER_TICK = "timer:tick",
  TIMER_WARNING = "timer:warning",

  -- Input events
  BUFFER_CHANGE = "buffer:change",
  CURSOR_MOVE = "cursor:move",
}

return M
