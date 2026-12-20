-- ' starts lifetimes (&'a, <'a>) far more often than char literals, so don't auto-pair it
vim.keymap.set("i", "'", "'", { buffer = true })
