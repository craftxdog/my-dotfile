# Configuracion de Neovim

La configuracion conserva LazyVim y adapta funciones de
[craftzdog/dotfiles](https://github.com/craftzdog/dotfiles). El repositorio de
referencia utiliza `vim.pack`; aqui se mantienen `lazy.nvim`, Telescope y
Neo-tree para conservar los flujos existentes.

## Git y LazyGit

- `<leader>gg`: abrir LazyGit en la raiz Git; `<leader>gG`: abrirlo en el directorio actual.
- Dentro de LazyGit, `?` muestra y filtra los atajos y comandos personalizados.
  `C` vuelve a abrir el commit con el editor; Commitizen sigue disponible en `?`.
- El registro de comandos esta oculto por defecto y se puede alternar con `@`.
- `<leader>dv`: vista CodeDiff; `<leader>dh`: historial del archivo;
  `<leader>dH`: historial del repositorio.
- `<leader>yf` y `<leader>yp`: copiar la ruta relativa o absoluta con el numero
  de linea al portapapeles.

## Claude Code

Requiere el CLI `claude` en el `PATH`. Los atajos vienen del extra
`ai.claudecode` de LazyVim:

- `<leader>ac`: abrir u ocultar Claude; `<leader>af`: enfocarlo.
- `<leader>aC`: continuar la ultima conversacion; `<leader>ar`: elegir una anterior.
- `<leader>ab`: agregar el buffer actual; `<leader>as` en modo visual: enviar la seleccion.
- `<leader>aa` y `<leader>ad`: aceptar o rechazar los cambios propuestos.
- `<C-q>` dentro de Claude: pasar a modo normal para moverse con `j`/`k`,
  `<C-u>`/`<C-d>`, `gg`/`G`, `/` y copiar con `v` e `y`. `i` vuelve a escribir.
- `<C-h>` dentro de Claude: volver al editor.

Para usar Claude en un panel de tmux, abrelo en el mismo directorio que Neovim y
ejecuta `/ide` para conectarlo con el editor.

## Lenguajes

Mason gestiona los servidores LSP. Ejecuta `:Mason` para consultar su estado y
`:checkhealth vim.lsp` para diagnosticar conexiones. Hay soporte configurado
para TypeScript/JavaScript, Python, Astro, Svelte, Vue, Prisma,
Shell, C/C++, CMake, Go, YAML, JSON, TOML y otros lenguajes de los extras de
LazyVim. MDX usa el parser Markdown y JSONC usa el parser JSON.
Tombi proporciona el servidor de lenguaje para TOML.

El diagnostico SQL de Sqruff se activa en proyectos con un archivo `.sqruff`,
por ejemplo:

```ini
[sqruff]
dialect = postgres
```

## Seguridad y mantenimiento

Los archivos `.lazy.lua` de proyectos no se ejecutan automaticamente. Para
activar esa funcionalidad en repositorios de confianza, cambia `local_spec` en
`lua/config/lazy.lua`. El comando `:SecurityScan` analiza el proyecto con
Gitleaks; revisa sus resultados antes de compartir archivos o commits.

El 2026-11-11, `npm audit --omit=dev` reporto avisos de dependencias transitivas
en los servidores de Bash, Prisma, PHP y Svelte. Estos informes corresponden a
las dependencias de las herramientas, no necesariamente a codigo vulnerable en
tus proyectos. Las versiones disponibles no ofrecian una correccion automatica
sin cambios incompatibles; revisa sus actualizaciones en `:Mason` antes de
aplicar cambios forzados.

Para comprobar la configuracion instalada:

```sh
nvim -i NONE --headless '+luafile tests/smoke.lua'
```

La prueba requiere ejecutar el comando desde este directorio y tener instalados
los parsers gestionados por Tree-sitter. `:checkhealth lazy`, `:checkhealth
vim.lsp` y `:checkhealth nvim-treesitter` ayudan a diagnosticar problemas.
