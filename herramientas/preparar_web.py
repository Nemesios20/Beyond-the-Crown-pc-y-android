"""Prepara la exportación web de Godot para publicarla como página de Claude.

El servidor de páginas solo acepta ciertos tipos de archivo (no .pck) y archivos
de hasta 32 MB. Por eso el motor (index.wasm) y los datos del juego (index.pck)
se comprimen con gzip y se guardan dentro de archivos .js. Al cargar la página,
un pequeño código los descomprime en el navegador y se los entrega a Godot.
Además, así la descarga baja de unos 44 MB a unos 13 MB.

Uso: python3 preparar_web.py build/web build/web-publicar
"""
import base64, gzip, os, re, shutil, sys

origen, destino = sys.argv[1], sys.argv[2]
shutil.rmtree(destino, ignore_errors=True)
os.makedirs(destino)
for f in os.listdir(origen):
    if f not in ("index.wasm", "index.pck", "index.html"):
        shutil.copy(os.path.join(origen, f), destino)

def a_js(archivo, nombre_js, variable):
    datos = gzip.compress(open(os.path.join(origen, archivo), "rb").read(), 9)
    b64 = base64.b64encode(datos).decode()
    open(os.path.join(destino, nombre_js), "w").write("window.%s=\"%s\";\n" % (variable, b64))

a_js("index.wasm", "motor.js", "__BTC_MOTOR")
a_js("index.pck", "datos.js", "__BTC_DATOS")

cargador = """<meta name="claude:search" content="Juego de pelea de lado en pixel art del mundo de Beyond the Crown. Creas tu personaje, el destino decide tus líneas mágicas, tu magia y tu escuela, y peleas contra monstruos, alumnos rivales y un villano, con diálogos entre etapas. Es un beat 'em up con controles táctiles para el celular y teclado en la PC.">
<script>
(() => {
  const archivos = {"index.wasm": ["motor.js", "__BTC_MOTOR", "application/wasm"], "index.pck": ["datos.js", "__BTC_DATOS", "application/octet-stream"]};
  const cargarScript = (src) => new Promise((ok, mal) => {
    const s = document.createElement("script");
    s.src = src; s.onload = ok; s.onerror = () => mal(new Error("No se pudo cargar " + src));
    document.head.appendChild(s);
  });
  const fetchOriginal = window.fetch.bind(window);
  window.fetch = async (url, opciones) => {
    const u = typeof url === "string" ? url : (url && url.url) || "";
    for (const nombre in archivos) {
      if (u.endsWith(nombre)) {
        const [js, variable, tipo] = archivos[nombre];
        if (!window[variable]) await cargarScript(js);
        const bin = atob(window[variable]);
        const bytes = new Uint8Array(bin.length);
        for (let i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
        const flujo = new Blob([bytes]).stream().pipeThrough(new DecompressionStream("gzip"));
        const datos = await new Response(flujo).arrayBuffer();
        return new Response(datos, { status: 200, headers: { "Content-Type": tipo, "Content-Length": String(datos.byteLength) } });
      }
    }
    return fetchOriginal(url, opciones);
  };
})();
</script>
"""
html = open(os.path.join(origen, "index.html"), encoding="utf-8").read()
html = html.replace('<html lang="en">', '<html lang="es">')
html = html.replace("</title>", "</title>\n" + cargador, 1)
html = html.replace('"ensureCrossOriginIsolationHeaders":true', '"ensureCrossOriginIsolationHeaders":false')
open(os.path.join(destino, "index.html"), "w", encoding="utf-8").write(html)
for f in sorted(os.listdir(destino)):
    print(f, os.path.getsize(os.path.join(destino, f)))
# IMPORTANTE: hay que publicar TODOS los archivos de la lista de arriba.
# Los dos "...worklet.js" son el motor de sonido de Godot: sin ellos el juego queda mudo.
print("\nPublica TODOS estos archivos (los .worklet.js son el sonido: sin ellos no se oye nada).")
