return {
  "xeluxee/competitest.nvim",
  dependencies = "MunifTanjim/nui.nvim",
  cmd = "CompetiTest",
  keys = {
    { "<leader>cpr", "<cmd>CompetiTest run<cr>", desc = "CP: Run testcases" },
    { "<leader>cpa", "<cmd>CompetiTest add_testcase<cr>", desc = "CP: Add testcase" },
    { "<leader>cpe", "<cmd>CompetiTest edit_testcase<cr>", desc = "CP: Edit testcase" },
    { "<leader>cpd", "<cmd>CompetiTest delete_testcase<cr>", desc = "CP: Delete testcase" },
    { "<leader>cpp", "<cmd>CompetiTest receive problem<cr>", desc = "CP: Receive problem" },
    { "<leader>cpC", "<cmd>CompetiTest receive contest<cr>", desc = "CP: Receive contest" },
  },
  config = function()
    -- Helper: detect platform from URL
    local function detect_platform(url)
      if url:match("codeforces%.com") then
        return "codeforces"
      elseif url:match("atcoder%.jp") then
        return "atcoder"
      else
        return "unknown"
      end
    end
    -- Helper: parse Codeforces URL to determine type and extract numbers
    local function parse_codeforces_url(url)
      -- Contest: /contest/2210/problem/F
      local contest_num = url:match("/contest/(%d+)/")
      if contest_num then
        return { type = "contest", number = contest_num }
      end
      -- Gym: /gym/106449/problem/A
      local gym_num = url:match("/gym/(%d+)/")
      if gym_num then
        return { type = "gym", number = gym_num }
      end
      -- Problemset: /problemset/problem/2214/I
      local problem_num = url:match("/problemset/problem/(%d+)/")
      if problem_num then
        return { type = "problem", number = problem_num }
      end
      -- Fallback
      return { type = "unknown", number = "unknown" }
    end
    -- Helper: parse AtCoder URL to extract contest ID
    local function parse_atcoder_url(url)
      -- Extract contest ID from: /contests/abc452/tasks/...
      local contest_id = url:match("/contests/([^/]+)/")
      if contest_id then
        return { contest_id = contest_id }
      end
      -- Fallback
      return { contest_id = "unknown" }
    end
    -- Helper: extract AtCoder problem letter from URL
    local function extract_atcoder_problem(task_name, url)
      -- Try to extract from task ID in URL first
      -- Example: /tasks/abc452_a → extract "a"
      local task_id = url:match("/tasks/([^/]+)")
      if task_id then
        -- Split by underscore, get last part, uppercase
        local letter = task_id:match("_(%w+)$")
        if letter then
          return letter:upper()
        end
      end
      -- Fallback: extract from task name (first word before dot/space)
      local problem = task_name:match("^(%w+)")
      return problem and problem:upper() or "UNKNOWN"
    end
    require("competitest").setup({
      -- Custom function to create proper directory structure
      received_problems_path = function(task, file_extension)
        local platform = detect_platform(task.url)
        local base = vim.fn.getcwd()
        if platform == "codeforces" then
          -- Codeforces logic
          local info = parse_codeforces_url(task.url)
          local problem = task.name:match("^(%w+)"):upper()
          if info.type == "contest" then
            return string.format("%s/CF/contests/%s/%s.%s", base, info.number, problem, file_extension)
          elseif info.type == "gym" then
            return string.format("%s/CF/gyms/%s/%s.%s", base, info.number, problem, file_extension)
          elseif info.type == "problem" then
            return string.format("%s/CF/problems/%s/%s.%s", base, info.number, problem, file_extension)
          else
            return string.format("%s/CF/unknown/%s.%s", base, problem, file_extension)
          end
        elseif platform == "atcoder" then
          -- AtCoder logic
          local info = parse_atcoder_url(task.url)
          local problem = extract_atcoder_problem(task.name, task.url)
          return string.format("%s/AC/%s/%s.%s", base, info.contest_id, problem, file_extension)
        else
          -- Unknown platform - fallback to root unknown folder
          local problem = task.name:match("^(%w+)"):upper() or "UNKNOWN"
          return string.format("%s/unknown/%s.%s", base, problem, file_extension)
        end
      end,
      -- Custom function for contest directory
      received_contests_directory = function(task, file_extension)
        local platform = detect_platform(task.url)
        local base = vim.fn.getcwd()
        if platform == "codeforces" then
          -- Codeforces logic
          local info = parse_codeforces_url(task.url)
          if info.type == "contest" then
            return string.format("%s/CF/contests/%s", base, info.number)
          elseif info.type == "gym" then
            return string.format("%s/CF/gyms/%s", base, info.number)
          elseif info.type == "problem" then
            return string.format("%s/CF/problems/%s", base, info.number)
          else
            return string.format("%s/CF/unknown", base)
          end
        elseif platform == "atcoder" then
          -- AtCoder logic
          local info = parse_atcoder_url(task.url)
          return string.format("%s/AC/%s", base, info.contest_id)
        else
          -- Unknown platform
          return string.format("%s/unknown", base)
        end
      end,
      -- Custom function for problems in a contest: A.cpp, B.cpp, etc.
      received_contests_problems_path = function(task, file_extension)
        local platform = detect_platform(task.url)
        if platform == "atcoder" then
          local problem = extract_atcoder_problem(task.name, task.url)
          return string.format("%s.%s", problem, file_extension)
        else
          -- Codeforces and others
          local problem = task.name:match("^(%w+)"):upper()
          return string.format("%s.%s", problem, file_extension)
        end
      end,
      -- Testcase storage: .testcases/A.testcases
      testcases_directory = ".testcases",
      testcases_use_single_file = true,
      testcases_auto_detect_storage = true,
      testcases_single_file_format = "$(FNOEXT).testcases",
      -- No template file
      template_file = false,
      evaluate_template_modifiers = false,
      -- Compile to build directory (simple flat naming)
      compile_directory = ".",
      compile_command = {
        cpp = {
          exec = "g++-15",
          args = {
            "-std=c++20",
            "-O2",
            "-Wall",
            "$(FNAME)",
            "-o",
            vim.env.CP_BUILD_DIR and (vim.env.CP_BUILD_DIR .. "/$(FNOEXT)") or "$(FNOEXT)",
          },
        },
      },
      -- Run from build directory
      run_command = {
        cpp = {
          exec = vim.env.CP_RUN_PREFIX and (vim.env.CP_RUN_PREFIX .. "/$(FNOEXT)") or "$(FNOEXT)",
        },
      },
      -- Save file before running
      save_current_file = true,
      save_all_files = false,
      -- UI settings
      floating_border = "rounded",
      floating_border_highlight = "FloatBorder",
      -- Test execution
      maximum_time = 5000,
      multiple_testing = -1,
      -- Competitive Companion
      companion_port = 27121,
      receive_print_message = true,
      received_files_extension = "cpp",
      received_problems_prompt_path = false,
      received_contests_prompt_directory = false,
      received_contests_prompt_extension = false,
      open_received_problems = true,
      open_received_contests = true,
      replace_received_testcases = false,
    })
  end,
}
