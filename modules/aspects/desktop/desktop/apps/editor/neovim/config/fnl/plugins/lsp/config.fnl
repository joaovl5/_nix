(import-macros {: do-req : let-req : plugin : key} :./lib/init-macros)

(local {: v/fs-stat : v/usercmd : v/autocmd} (require :lib/nvim))

(fn set_python_path [path]
  (let [clients (vim.lsp.get_clients {:bufnr (vim.api.nvim_get_current_buf)
                                      :name :basedpyright})]
    (each [_ client (ipairs clients)]
      (if (not= nil client.settings)
          (set client.settings.python
               (vim.tbl_deep_extend :force
                                    (or client.settings.python {})
                                    {:pythonPath path}))
          (set client.config.settings
               (vim.tbl_deep_extend :force
                                    (or client.config.settings {})
                                    {:python {:pythonPath path}})))
      (client.notify :workspace/didChangeConfiguration {:settings nil}))))

(fn do_basedpyright_attach [client bufnr]
  (v/usercmd bufnr
             :LspPyrightOrganizeImports
             {:desc "Organize Imports"}
             #(client:exec_cmd {:command :basedpyright.organizeimports
                                :arguments {vim.uri_from_bufnr bufnr}}))
  (v/usercmd bufnr
             :LspPyrightSetPythonPath
             {:desc "Set Python Path" :nargs 1 :complete :file}
             set_python_path))

(fn get_basedpyright_root_dir [bufnr on_dir]
  (on_dir (vim.fs.root (vim.api.nvim_buf_get_name bufnr)
                       [:uv.lock
                        :pyrightconfig.json
                        :pyproject.toml
                        :setup.py
                        :setup.cfg
                        :requirements.txt
                        :Pipfile
                        :.git])))

(fn get_fennel_root_dir [bufnr on_dir]
  (let [fname (vim.api.nvim_buf_get_name bufnr)
        has_fls_cfg #(= :file (. (or (v/fs-stat (vim.fs.joinpath $1
                                                                 :flsproject.fnl))
                                     {}) :type))]
    (on_dir (or (: (vim.iter (vim.fs.parents fname)) :find has_fls_cfg)
                (vim.fs.root 0 :.git)))))

(fn disable-semantic-tokens [args]
  "Opt out of LSP semantic highlighting (buggy; handled by treesitter instead)."
  (let [client (vim.lsp.get_client_by_id args.data.client_id)]
    (when client
      (set client.server_capabilities.semanticTokensProvider nil))))

(local basedpyright_conf
       {:cmd [:uv :run :basedpyright-langserver :--stdio]
        :on_attach do_basedpyright_attach
        :root_dir get_basedpyright_root_dir
        :settings {:basedpyright {:analysis {:autoSearchPaths true
                                             :typeCheckingMode :recommended
                                             :diagnosticMode :workspace
                                             :reportUnknownParameterType false
                                             :reportExplicitAny false}}}})

(fn mk_lsp []
  "Setup language servers."
  (let [schemastore (require :schemastore)
        blink (require :blink.cmp)
        servers
        {:svelte {}
         ; :basedpyright basedpyright_conf
         :ruff {:server_capabilities {:hoverProvider false}}
         ; :pyrefly {:cmd [:uv :run :pyrefly :lsp]}
         :ty {}
         :buf_ls {}
         :pest_ls {}
         :gopls {}
         :glsl_analyzer {}
         :nickel_ls {}
         :tsc {}
         :nushell {}
         :ocamllsp {}
         :clangd {:cmd [:clangd :--background-index]}
         :hls {}
         :tombi {}
         :tsp_server {}
         :biome {}
         :astro {}
         :rumdl {}
         :janet_lsp {:cmd [:sh :-c "jpm janet $(which janet-lsp)"]}
         :nimls {}
         :lua_ls {:cmd [:lua-language-server]
                  :settings {:Lua {:completion {:callSnippet :Replace}}}}
         :fennel_ls {:cmd [:fennel-ls]
                     :single_file_support true
                     :root_dir get_fennel_root_dir}
         :jsonls {:cmd [:jsonls]
                  :settings {:json {:schemas (schemastore.json.schemas)}}}
         ; :winterls {:cmd [:winter :langserver]
         ;            :filetypes [:winter]}
         :nil {:cmd [:nil]
               :filetypes [:nix]
               :root_markers [:flake.nix :.git]
               :settings {:nil {:nix {:flake {:autoArchive true
                                              :autoEvalInputs false
                                              :nixpkgsInputName :nixpkgs}}}}}}]
    (v/autocmd :LspAttach {:callback disable-semantic-tokens})
    (each [server config (pairs servers)]
      (vim.lsp.config server config)
      (vim.lsp.config server (blink.get_lsp_capabilities))
      (vim.lsp.enable server))))

[(plugin :nvimtools/none-ls.nvim
         {:dependencies [:nvim-lua/plenary.nvim :nvimtools/none-ls-extras.nvim]
          :event :VeryLazy
          :opts (fn []
                  (let [nu (. (require :null-ls) :builtins)]
                    {:sources [; general
                               nu.diagnostics.gitleaks
                               nu.hover.dictionary
                               ; dockerfile
                               nu.diagnostics.hadolint
                               ; .sh
                               nu.hover.printenv
                               ; fish
                               nu.diagnostics.fish
                               ; nix
                               nu.formatting.alejandra
                               nu.diagnostics.statix
                               nu.code_actions.statix
                               nu.diagnostics.deadnix]}))})
 (plugin :neovim/nvim-lspconfig
         {:config mk_lsp
          :event :VeryLazy
          :dependencies [:b0o/schemastore.nvim]})]

; (plugin :artemave/workspace-diagnostics.nvim
;         {:event :LspAttach :opts {}})]})]
