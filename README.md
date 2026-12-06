# 🧹 limpia-cache-mac

![prueba en macOS](https://github.com/henocgreen/limpia-cache-mac/actions/workflows/probar.yml/badge.svg)

**Libera gigas de espacio en tu Mac borrando cachés, sin miedo y sin apps de pago.**

Spotify, Chrome, Apple Music, Xcode, npm… cada app guarda "caché" que crece sin parar. En una MacBook de 256 GB eso puede ser **10 GB o más**. Este script te dice cuánto ocupa cada una y te deja elegir cuáles limpiar.

> **English:** A tiny, readable zsh script that shows how much space app caches use on your Mac and lets you move the ones you choose into a quarantine folder, fully reversible. No install, no admin rights, no internet.

```text
🧹 Cachés de 100 MB o más:

    9.1 GB  ~/Library/Caches/com.apple.Music
    1.8 GB  ~/Library/Caches/com.spotify.client
    740 MB  ~/Library/Caches/Google
    310 MB  ~/Library/Caches/Homebrew

  Total:  11.9 GB
```

## 🚀 Cómo usarlo

Abre la app **Terminal** (Cmd + Espacio, escribe "Terminal") y pega:

```bash
git clone https://github.com/henocgreen/limpia-cache-mac.git
cd limpia-cache-mac
zsh limpia-cache.sh
```

¿No tienes `git`? En esta página pulsa **Code › Download ZIP**, descomprímelo y luego:

```bash
cd ~/Downloads/limpia-cache-mac-main
zsh limpia-cache.sh
```

### Opciones

| Comando | Qué hace |
|---------|----------|
| `zsh limpia-cache.sh` | Solo muestra cuánto ocupa cada caché |
| `zsh limpia-cache.sh --aplicar` | Te pregunta una por una y mueve las que digas que sí |
| `zsh limpia-cache.sh --min 500` | Solo cachés de 500 MB o más (por defecto 100) |
| `zsh limpia-cache.sh --solo spotify` | Solo las que se llamen como "spotify" |
| `zsh deshacer.sh ~/Cuarentena-Mac/limpia-cache-FECHA` | Regresa todo como estaba |

Cuando muevas una caché, **cierra esa app antes**. La app volverá a crear su caché, más pequeña, la próxima vez que la abras. El espacio se libera de verdad cuando mandas la carpeta de `~/Cuarentena-Mac` a la Papelera y la vacías.

## 🛡️ Seguro por diseño

- **Primero solo muestra.** Sin `--aplicar` no cambia nada.
- **Nada se borra.** Lo que se mueve va a `~/Cuarentena-Mac/`; tú decides cuándo mandarlo a la Papelera.
- **Todo se deshace** con `./deshacer.sh`, que regresa cada cosa a su lugar sin sobrescribir nada.
- **Código corto y legible**, comentado en español: léelo antes de correrlo.
- **Sin instalar nada**, sin permisos de administrador y sin conexión a internet.

## 🧰 Más herramientas para tu Mac

| Repo | Qué hace |
|------|----------|
| [limpia-cache-mac](https://github.com/henocgreen/limpia-cache-mac) | 🧹 Libera gigas de caché sin miedo |
| [memoria-mac](https://github.com/henocgreen/memoria-mac) | 🧠 ¿Por qué va lenta mi Mac? |
| [duplicados-mac](https://github.com/henocgreen/duplicados-mac) | 👯 Encuentra archivos repetidos |
| [ordena-escritorio-mac](https://github.com/henocgreen/ordena-escritorio-mac) | 🗂️ Escritorio ordenado en un comando |
| [mejora-tu-mac](https://github.com/henocgreen/mejora-tu-mac) | 🩺 Diagnóstico completo y reglas para agentes de IA |

Funciona en macOS 13 o más nuevo, con chip Apple (M1, M2, M3, M4…) o Intel.

## 📄 Licencia

[MIT](LICENSE): úsalo, cámbialo y compártelo.
