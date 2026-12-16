local function security_scan()
  if vim.fn.executable("gitleaks") ~= 1 then
    vim.notify("gitleaks is not installed yet; run :Mason", vim.log.levels.ERROR)
    return
  end

  local root = LazyVim.root()
  vim.notify("Scanning for secrets in " .. root, vim.log.levels.INFO)
  vim.system({
    "gitleaks",
    "dir",
    "--no-banner",
    "--redact",
    "--report-format=json",
    "--report-path=-",
    "--exit-code=0",
    root,
  }, { text = true }, function(result)
    vim.schedule(function()
      if result.code ~= 0 then
        vim.notify(result.stderr ~= "" and result.stderr or "Gitleaks scan failed", vim.log.levels.ERROR)
        return
      end
      local ok, findings = pcall(vim.json.decode, result.stdout)
      if not ok then
        vim.notify("Gitleaks returned an unreadable report", vim.log.levels.ERROR)
        return
      end
      local items = vim.tbl_map(function(finding)
        return {
          filename = finding.File,
          lnum = finding.StartLine,
          col = finding.StartColumn,
          text = finding.Description,
          type = "E",
        }
      end, findings)
      vim.fn.setqflist({}, "r", { title = "Gitleaks security scan", items = items })
      if #items == 0 then
        vim.notify("Security scan complete: no secrets found", vim.log.levels.INFO)
      else
        vim.cmd("copen")
        vim.notify(("Security scan found %d potential secret(s)"):format(#items), vim.log.levels.WARN)
      end
    end)
  end)
end

return {
  {
    "mfussenegger/nvim-lint",
    keys = {
      { "<leader>cs", security_scan, desc = "Scan current project for secrets" },
    },
    init = function()
      vim.api.nvim_create_user_command("SecurityScan", security_scan, { desc = "Scan current project for secrets" })
    end,
  },
}
