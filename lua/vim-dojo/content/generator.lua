-- vim-dojo/content/generator.lua
-- Challenge content generation

local M = {}

-- Word lists for generating content
M.words = {
  common = {
    "the", "be", "to", "of", "and", "a", "in", "that", "have", "it",
    "for", "not", "on", "with", "he", "as", "you", "do", "at", "this",
    "but", "his", "by", "from", "they", "we", "say", "her", "she", "or",
    "an", "will", "my", "one", "all", "would", "there", "their", "what",
  },
  programming = {
    "function", "return", "const", "let", "var", "if", "else", "for",
    "while", "class", "import", "export", "async", "await", "try", "catch",
    "new", "this", "super", "extends", "implements", "interface", "type",
    "public", "private", "static", "void", "null", "undefined", "true", "false",
  },
  identifiers = {
    "foo", "bar", "baz", "qux", "data", "result", "value", "item", "list",
    "count", "index", "temp", "user", "name", "id", "key", "config", "options",
    "handler", "callback", "response", "request", "error", "message", "status",
  },
}

-- Character sets
M.chars = {
  lowercase = "abcdefghijklmnopqrstuvwxyz",
  uppercase = "ABCDEFGHIJKLMNOPQRSTUVWXYZ",
  digits = "0123456789",
  symbols = "!@#$%^&*()_+-=[]{}|;':\",./<>?",
  brackets = "()[]{}",
  quotes = "\"'`",
}

--- Get random element from table
---@param tbl table
---@return any
function M.random_element(tbl)
  return tbl[math.random(#tbl)]
end

--- Get random character from string
---@param str string
---@return string
function M.random_char(str)
  local idx = math.random(#str)
  return str:sub(idx, idx)
end

--- Generate random word
---@param category string|nil Word category (common, programming, identifiers)
---@return string
function M.random_word(category)
  category = category or "common"
  local words = M.words[category] or M.words.common
  return M.random_element(words)
end

--- Generate random sentence
---@param word_count number Number of words
---@param category string|nil Word category
---@return string
function M.random_sentence(word_count, category)
  local words = {}
  for _ = 1, word_count do
    table.insert(words, M.random_word(category))
  end
  return table.concat(words, " ")
end

--- Generate random line with specific length
---@param min_len number Minimum length
---@param max_len number Maximum length
---@return string
function M.random_line(min_len, max_len)
  local target_len = math.random(min_len, max_len)
  local line = ""

  while #line < target_len do
    local word = M.random_word()
    if #line == 0 then
      line = word
    else
      line = line .. " " .. word
    end
  end

  return line:sub(1, target_len)
end

--- Generate multiple random lines
---@param count number Number of lines
---@param min_len number Minimum line length
---@param max_len number Maximum line length
---@return string[]
function M.random_lines(count, min_len, max_len)
  local lines = {}
  for _ = 1, count do
    table.insert(lines, M.random_line(min_len, max_len))
  end
  return lines
end

--- Generate a grid for HJKL movement
---@param width number Grid width
---@param height number Grid height
---@param fill_char string Character to fill with
---@param target_char string Target character
---@return table { lines, target_pos }
function M.generate_grid(width, height, fill_char, target_char)
  fill_char = fill_char or "."
  target_char = target_char or "X"

  local lines = {}
  local target_row = math.random(1, height)
  local target_col = math.random(0, width - 1)

  for row = 1, height do
    local line = ""
    for col = 0, width - 1 do
      if row == target_row and col == target_col then
        line = line .. target_char
      else
        line = line .. fill_char
      end
    end
    table.insert(lines, line)
  end

  return {
    lines = lines,
    target_pos = { row = target_row, col = target_col },
  }
end

--- Generate text with a word to find
---@param line_count number Number of lines
---@param target_word string Word to find
---@return table { lines, target_pos }
function M.generate_text_with_target(line_count, target_word)
  local lines = {}
  local target_line = math.random(1, line_count)

  for i = 1, line_count do
    if i == target_line then
      -- Generate line with target word
      local before = M.random_sentence(math.random(2, 5))
      local after = M.random_sentence(math.random(2, 5))
      lines[i] = before .. " " .. target_word .. " " .. after
    else
      lines[i] = M.random_sentence(math.random(5, 10))
    end
  end

  -- Find target position
  local col = string.find(lines[target_line], target_word, 1, true) - 1

  return {
    lines = lines,
    target_pos = { row = target_line, col = col },
    target_word = target_word,
  }
end

--- Generate text with a character to find (for f/F/t/T)
---@param target_char string Character to find
---@return table { line, target_col, start_col }
function M.generate_char_hunt_line(target_char)
  -- Generate a line with the target character
  local words = {}
  local target_word_idx = math.random(3, 7)

  for i = 1, 10 do
    local word
    if i == target_word_idx then
      -- Insert word containing target char
      word = M.random_word()
      local insert_pos = math.random(1, #word)
      word = word:sub(1, insert_pos - 1) .. target_char .. word:sub(insert_pos)
    else
      -- Regular word (avoid target char)
      repeat
        word = M.random_word()
      until not string.find(word, target_char, 1, true)
    end
    table.insert(words, word)
  end

  local line = table.concat(words, " ")
  local target_col = string.find(line, target_char, 1, true) - 1
  local start_col = 0 -- Start at beginning

  return {
    line = line,
    target_col = target_col,
    start_col = start_col,
    target_char = target_char,
  }
end

--- Generate text with quotes/brackets for text objects
---@param delimiter string Delimiter type ("quotes", "parens", "braces", "brackets")
---@return table { line, inner_text, start_col }
function M.generate_text_object_line(delimiter)
  local delims = {
    quotes = { '"', '"' },
    single_quotes = { "'", "'" },
    parens = { "(", ")" },
    braces = { "{", "}" },
    brackets = { "[", "]" },
  }

  local pair = delims[delimiter] or delims.quotes
  local left, right = pair[1], pair[2]

  local before = M.random_sentence(math.random(2, 4))
  local inner = M.random_sentence(math.random(2, 3))
  local after = M.random_sentence(math.random(2, 4))

  local line = before .. " " .. left .. inner .. right .. " " .. after
  local start_col = #before + 2 -- Position inside the delimiters

  return {
    line = line,
    inner_text = inner,
    left_delim = left,
    right_delim = right,
    start_col = start_col,
    expected_after_di = before .. " " .. left .. right .. " " .. after,
    expected_after_da = before .. "  " .. after,
  }
end

--- Generate Go function for code navigation
---@return table { lines, functions }
function M.generate_go_code()
  local functions = {
    "func main()",
    "func handleRequest(w http.ResponseWriter, r *http.Request)",
    "func (s *Server) Start() error",
    "func parseConfig(path string) (*Config, error)",
    "func NewClient(opts ...Option) *Client",
  }

  local lines = {
    "package main",
    "",
    "import (",
    '\t"fmt"',
    '\t"net/http"',
    ")",
    "",
  }

  local func_positions = {}

  for i, func_sig in ipairs(functions) do
    table.insert(func_positions, { row = #lines + 1, signature = func_sig })
    table.insert(lines, func_sig .. " {")
    table.insert(lines, '\tfmt.Println("Function ' .. i .. '")')
    table.insert(lines, "}")
    table.insert(lines, "")
  end

  return {
    lines = lines,
    functions = func_positions,
  }
end

--- Generate TypeScript code for navigation
---@return table { lines, methods }
function M.generate_typescript_code()
  local lines = {
    "interface User {",
    "  id: string;",
    "  name: string;",
    "}",
    "",
    "class UserService {",
    "  private users: Map<string, User> = new Map();",
    "",
  }

  local methods = {
    { signature = "  async getUser(id: string): Promise<User | null>", row = #lines + 1 },
  }

  table.insert(lines, "  async getUser(id: string): Promise<User | null> {")
  table.insert(lines, "    return this.users.get(id) || null;")
  table.insert(lines, "  }")
  table.insert(lines, "")

  table.insert(methods, { signature = "  async createUser(data: Partial<User>): Promise<User>", row = #lines + 1 })
  table.insert(lines, "  async createUser(data: Partial<User>): Promise<User> {")
  table.insert(lines, '    const user: User = { id: crypto.randomUUID(), name: data.name || "" };')
  table.insert(lines, "    this.users.set(user.id, user);")
  table.insert(lines, "    return user;")
  table.insert(lines, "  }")
  table.insert(lines, "")

  table.insert(methods, { signature = "  deleteUser(id: string): boolean", row = #lines + 1 })
  table.insert(lines, "  deleteUser(id: string): boolean {")
  table.insert(lines, "    return this.users.delete(id);")
  table.insert(lines, "  }")
  table.insert(lines, "}")

  return {
    lines = lines,
    methods = methods,
  }
end

-- Seed random on load
math.randomseed(os.time())

return M
