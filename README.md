<div align="center">

<h1><code>pwn-check</code></h1>
<p><strong>Auditoría rápida de contraseñas filtradas desde la terminal.</strong></p>
<p>Construido en Bash · Modelo <em>k-anonymity</em> · Cero exposición de tu clave</p>

![Bash](https://img.shields.io/badge/Shell-Bash-4EAA25?style=flat-square&logo=gnubash&logoColor=white)
![Platform](https://img.shields.io/badge/OS-Linux%20%7C%20macOS%20%7C%20Git%20Bash-0078D6?style=flat-square)
![API](https://img.shields.io/badge/API-HIBP%20Range-009688?style=flat-square)
![License](https://img.shields.io/badge/License-MIT-181717?style=flat-square)

</div>

---

## ¿Por qué usar `pwn-check`?

La mayoría de comprobadores web te piden escribir tu contraseña en un formulario y enviarla a un servidor externo. **`pwn-check`** invierte el proceso:

- **Tu contraseña nunca sale de tu equipo:** se procesa en memoria con `read -rs` (no se muestra ni se guarda en el historial).
- **Solo viajan 5 caracteres:** se calcula el hash SHA-1 en local y únicamente se consulta el prefijo contra la API pública de *Have I Been Pwned* (`Add-Padding: true`).
- **Comparación 100% local:** el script cruza el resto del hash en tu propia máquina.

---

## Instalación

```bash
git clone [https://github.com/Fernandez-Nico/pwn-check.git](https://github.com/Fernandez-Nico/pwn-check.git)
cd pwn-check
chmod +x pwn-check.sh
```

**Requisitos:** `bash`, `curl`, `awk`, `tr` y `sha1sum` (o `shasum`).

---

## Uso y ejemplos

```bash
# Modo interactivo (la contraseña no se muestra al escribir)
./pwn-check.sh

# Modo silencioso (ideal para encadenar en otros scripts)
./pwn-check.sh -q

# Mostrar ayuda
./pwn-check.sh --help
```

**Ejemplo real en consola:**

```text
$ ./pwn-check.sh
Introduce la contraseña a comprobar (no se mostrará en pantalla):
⚠️  Encontrada en brechas conocidas: 18645 veces.
Recomendación: no uses esta contraseña y cámbiala donde la tengas.

$ ./pwn-check.sh
Introduce la contraseña a comprobar (no se mostrará en pantalla):
✅ No se han encontrado coincidencias en brechas conocidas.
```

---

## Referencia rápida

| Opción / Código | Resultado |
| :--- | :--- |
| `-q`, `--quiet` | Imprime únicamente el número de coincidencias (`0` si es segura). |
| `-h`, `--help` | Muestra la ayuda por pantalla. |
| `exit 0` | Contraseña no encontrada en brechas conocidas. |
| `exit 1` | Error de argumentos, dependencias o conexión con la API. |
| `exit 2` | Contraseña encontrada en filtraciones públicas. |

---

<p align="center"><sub>Hecho con Bash · Compatible con Linux y Windows (Git Bash) · Licenencia MIT</p>
