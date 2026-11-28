const root = new URL('./vendor/', import.meta.url);
let library;

async function open(bytes) {
  library ??= import(new URL('pdf.min.mjs', root).href);
  const { getDocument, GlobalWorkerOptions, AnnotationMode } = await library;
  GlobalWorkerOptions.workerSrc = new URL('pdf.worker.min.mjs', root).href;
  GlobalWorkerOptions.rendererSrc = new URL('pdf.renderer.min.mjs', root).href;
  const task = getDocument({
    data: bytes,
    enableXfa: false,
    cMapPacked: true,
    cMapUrl: new URL('cmaps/', root).href,
    iccUrl: new URL('iccs/', root).href,
    standardFontDataUrl: new URL('standard_fonts/', root).href,
    wasmUrl: new URL('wasm/', root).href,
    maxImageSize: 16 * 1024 * 1024,
    canvasMaxAreaInBytes: 48 * 1024 * 1024,
  });
  let document;
  try {
    document = await task.promise;
  } catch (error) {
    await task.destroy();
    throw error;
  }
  let activeRender;
  let generation = 0;
  let closed = false;
  return {
    pageCount: document.numPages,
    async render(pageNumber) {
      const revision = ++generation;
      activeRender?.cancel();
      const page = await document.getPage(pageNumber);
      if (closed || revision !== generation) throw Error('Page is no longer available');
      const viewport = page.getViewport({ scale: 1 });
      const scale = Math.min(2, 1600 / viewport.width, 2000 / viewport.height);
      const scaled = page.getViewport({ scale });
      const canvas = globalThis.document.createElement('canvas');
      canvas.width = Math.max(1, Math.ceil(scaled.width));
      canvas.height = Math.max(1, Math.ceil(scaled.height));
      const rendering = page.render({
        canvas, viewport: scaled, annotationMode: AnnotationMode.DISABLE,
      });
      activeRender = rendering;
      try {
        await rendering.promise;
        const bitmap = await new Promise((resolve) => canvas.toBlob(resolve, 'image/png'));
        if (!bitmap || closed || revision !== generation) throw Error('Page is no longer available');
        return new Uint8Array(await bitmap.arrayBuffer());
      } finally {
        if (activeRender === rendering) activeRender = undefined;
        canvas.width = 0;
        canvas.height = 0;
      }
    },
    async find(query, startAfter) {
      const needle = query.toLocaleLowerCase().normalize('NFC');
      for (let offset = 0; offset < document.numPages && !closed; offset++) {
        const pageNumber = ((startAfter + offset) % document.numPages) + 1;
        const page = await document.getPage(pageNumber);
        const text = await page.getTextContent();
        if (text.items.map((item) => item.str ?? ' ').join(' ')
            .toLocaleLowerCase().normalize('NFC').includes(needle)) return pageNumber;
      }
      return 0;
    },
    async close() {
      if (closed) return;
      closed = true;
      activeRender?.cancel();
      await task.destroy();
    },
  };
}

globalThis.horusDraftPdf = { open };
