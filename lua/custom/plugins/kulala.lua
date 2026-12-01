-- kulala.nvim — HTTP/gRPC/GraphQL client untuk file .http (kompatibel REST Client)
-- https://github.com/mistweaverco/kulala.nvim
--
-- Sejak v6 kulala-core closed-source dan butuh license token. Token dibaca dari
-- env KULALA_CORE_LICENSE_TOKEN saat pertama dipakai, lalu disimpan di
-- ~/.local/share/kulala-core (jangan taruh token di repo ini — repo publik).
--
-- Keys (ft http/rest): <CR> atau <leader>Rs kirim request di bawah kursor,
-- <leader>Rr replay, <leader>Ra kirim semua, <leader>Rb scratchpad,
-- <leader>Re pilih environment (.env / http-client.env.json).

vim.pack.add {
  { src = 'https://github.com/dont-be-evil-company/kulala.nvim', version = vim.version.range '8.*' },
}

require('kulala').setup { global_keymaps = true }
