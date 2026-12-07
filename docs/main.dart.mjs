// Compiles a dart2wasm-generated main module from `source` which can then
// be instantiated via the `instantiate` method.
//
// `source` needs to be a `Response` object (or promise thereof) e.g. created
// via the `fetch()` JS API.
export async function compileStreaming(source) {
  const builtins = {builtins: ['js-string'], importedStringConstants: ''};
  return new CompiledApp(
      await _compileStreaming(source, builtins), builtins);
}

// Compiles a dart2wasm-generated wasm module from `bytes` which is then
// instantiable via the `instantiate` method.
export async function compile(bytes) {
  const builtins = {builtins: ['js-string'], importedStringConstants: ''};
  return new CompiledApp(await WebAssembly.compile(bytes, builtins), builtins);
}

let _isCompileStreamingSupported;
async function _compileStreaming(source, builtins) {
  _isCompileStreamingSupported ??= WebAssembly.compileStreaming(
    new Response(
      new Uint8Array([0,97,115,109,1,0,0,0,1,4,1,96,0,0,2,23,1,14,119,97,115,109,58,106,115,45,115,116,114,105,110,103,4,99,97,115,116,0,0]),
      {headers: {'Content-Type': 'application/wasm'}},
    ),
    builtins,
  ).then(() => false, (e) => e instanceof WebAssembly.CompileError);
  if (await _isCompileStreamingSupported) {
    return WebAssembly.compileStreaming(source, builtins);
  }
  return WebAssembly.compile(await (await source).arrayBuffer(), builtins);
}

class CompiledApp {
  constructor(module, builtins) {
    this.module = module;
    this.builtins = builtins;
  }

  // The second argument is an options object containing:
  // `loadDeferredModules` is a JS function that takes an array of module names
  //   matching wasm files produced by the dart2wasm compiler. It also takes a
  //   callback that should be invoked for each loaded module with 2 arguments:
  //   (1) the module name, (2) the loaded module in a format supported by
  //   `WebAssembly.compile` or `WebAssembly.compileStreaming`. The callback
  //   returns a Promise that resolves when the module is instantiated.
  //   loadDeferredModules should return a Promise that resolves when all the
  //   modules have been loaded and the callback promises have resolved.
  // `loadDeferredId` is a JS function that takes load ID produced by the
  //   compiler when the `use-load-ids` option is passed. Each load ID maps to
  //   one or more wasm files as specified in the emitted JSON file. It also
  //   takes a callback that should be invoked for each loaded module with 2
  //   arguments: (1) the module name, (2) the loaded module in a format
  //   supported by `WebAssembly.compile` or `WebAssembly.compileStreaming`.
  //   The callback returns a Promise that resolves when the module is
  //   instantiated.
  //   loadDeferredId should return a Promise that resolves when all the
  //   modules have been loaded and the callback promises have resolved.
  async instantiate(additionalImports, {loadDeferredModules, loadDeferredId} = {}) {
    let dartInstance;

    // Prints to the console
    function printToConsole(value) {
      if (typeof dartPrint == "function") {
        dartPrint(value);
        return;
      }
      if (typeof console == "object" && typeof console.log != "undefined") {
        console.log(value);
        return;
      }
      if (typeof print == "function") {
        print(value);
        return;
      }

      throw "Unable to print message: " + value;
    }

    // A special symbol attached to functions that wrap Dart functions.
    const jsWrappedDartFunctionSymbol = Symbol("JSWrappedDartFunction");

    function finalizeWrapper(dartFunction, wrapped) {
      wrapped.dartFunction = dartFunction;
      wrapped[jsWrappedDartFunctionSymbol] = true;
      return wrapped;
    }

    // Imports
    const dart2wasm = {
            AB: () => globalThis.Math,
      AC: Function.prototype.call.bind(DataView.prototype.setUint32),
      AD: x0 => x0.devicePixelRatio,
      AE: x0 => x0.computedStyleMap(),
      AF: x0 => x0.changedTouches,
      AG: x0 => x0.state,
      AH: (x0,x1) => x0.writeText(x1),
      AI: x0 => x0.offsetWidth,
      AJ: (x0,x1) => x0.rust_arc_increment_strong_count_RustOpaque_flutter_rust_bridgefor_generatedRustAutoOpaqueInnerSqlDrill(x1),
      AK: () => {
        return typeof process != "undefined" &&
               Object.prototype.toString.call(process) == "[object process]" &&
               process.platform == "win32"
      },
      B: s => printToConsole(s),
      BB: (x0,x1,x2,x3) => x0.addEventListener(x1,x2,x3),
      BC: Function.prototype.call.bind(DataView.prototype.setInt16),
      BD: x0 => x0.height,
      BE: (o, p) => p in o,
      BF: x0 => x0.key,
      BG: (x0,x1) => x0.go(x1),
      BH: x0 => x0.unlock(),
      BI: x0 => x0.stopPropagation(),
      BJ: (x0,x1) => x0.rust_arc_decrement_strong_count_RustOpaque_flutter_rust_bridgefor_generatedRustAutoOpaqueInnerJavaDrill(x1),
      BK: () => {
        // On browsers return `globalThis.location.href`
        if (globalThis.location != null) {
          return globalThis.location.href;
        }
        return null;
      },
      C: Function.prototype.call.bind(Number.prototype.toString),
      CB: b => !!b,
      CC: Function.prototype.call.bind(DataView.prototype.setUint16),
      CD: x0 => x0.width,
      CE: (x0,x1) => { x0.textContent = x1 },
      CF: x0 => x0.identifier,
      CG: (x0,x1) => x0.querySelectorAll(x1),
      CH: (x0,x1) => x0.lock(x1),
      CI: x0 => x0.disabled,
      CJ: (x0,x1) => x0.rust_arc_increment_strong_count_RustOpaque_flutter_rust_bridgefor_generatedRustAutoOpaqueInnerJavaDrill(x1),
      CK: x0 => x0.abort(),
      D: Function.prototype.call.bind(BigInt.prototype.toString),
      DB: () => globalThis.document,
      DC: Function.prototype.call.bind(DataView.prototype.setUint8),
      DD: x0 => x0.screen,
      DE: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      DF: x0 => x0.touches,
      DG: (x0,x1) => x0.requestAnimationFrame(x1),
      DH: x0 => x0.orientation,
      DI: (x0,x1) => { x0.min = x1 },
      DJ: (x0,x1) => x0.rust_arc_decrement_strong_count_RustOpaque_flutter_rust_bridgefor_generatedRustAutoOpaqueInnerRustDrill(x1),
      DK: () => new AbortController(),
      E: (exn) => {
        let stackString = exn.toString();
        let frames = stackString.split('\n');
        let drop = 4;
        if (frames[0].startsWith('Error')) {
            drop += 1;
        }
        return frames.slice(drop).join('\n');
      },
      EB: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      EC: Function.prototype.call.bind(DataView.prototype.setInt8),
      ED: o => {
        if (o === null || o === undefined) return 0;
        if (typeof(o) === 'string') return 1;
        return 2;
      },
      EE: x0 => x0.matches,
      EF: x0 => x0.pressure,
      EG: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      EH: (x0,x1) => x0.querySelector(x1),
      EI: (x0,x1) => { x0.max = x1 },
      EJ: (x0,x1) => x0.rust_arc_increment_strong_count_RustOpaque_flutter_rust_bridgefor_generatedRustAutoOpaqueInnerRustDrill(x1),
      EK: (x0,x1) => globalThis.fetch(x0,x1),
      F: o => String(o),
      FB: (x0,x1) => x0.focus(x1),
      FC: Function.prototype.call.bind(DataView.prototype.getInt8),
      FD: x0 => x0.tabIndex,
      FE: (x0,x1) => x0.matchMedia(x1),
      FF: x0 => x0.tiltY,
      FG: x0 => x0.now(),
      FH: (x0,x1) => { x0.title = x1 },
      FI: (x0,x1) => { x0.disabled = x1 },
      FJ: x0 => x0.frb_get_rust_content_hash(),
      FK: (x0,x1,x2,x3,x4,x5) => ({method: x0,headers: x1,body: x2,credentials: x3,redirect: x4,signal: x5}),
      G: () => new Error().stack,
      GB: () => ({}),
      GC: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      GD: (x0,x1) => x0.contains(x1),
      GE: x0 => x0.matches,
      GF: x0 => x0.tiltX,
      GG: x0 => x0.performance,
      GH: (x0,x1) => x0.vibrate(x1),
      GI: (x0,x1) => { x0.scrollLeft = x1 },
      GJ: (x0,x1) => x0.append(x1),
      GK: (x0,x1) => x0.get(x1),
      H: s => JSON.stringify(s),
      HB: (o, p, v) => o[p] = v,
      HC: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      HD: x0 => x0.activeElement,
      HE: f => f.dartFunction,
      HF: x0 => x0.pointerType,
      HG: (d, digits) => d.toFixed(digits),
      HH: x0 => x0.arrayBuffer(),
      HI: (x0,x1) => { x0.spellcheck = x1 },
      HJ: (x0,x1) => x0.call(x1),
      HK: (x0,x1) => x0.forEach(x1),
      I: Function.prototype.call.bind(Number.prototype.toString),
      IB: () => [],
      IC: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      ID: x0 => x0.parentNode,
      IE: o => typeof o === 'function' && o[jsWrappedDartFunctionSymbol] === true,
      IF: x0 => x0.pointerId,
      IG: x0 => x0.maxHeight,
      IH: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      II: (x0,x1) => { x0.disabled = x1 },
      IJ: x0 => x0.call(),
      IK: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1,x2) { return wasmFunction(f,arguments.length,x0,x1,x2) }),
      J: Function.prototype.call.bind(String.prototype.indexOf),
      JB: (a, i) => a.push(i),
      JC: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      JD: x0 => x0.tagName,
      JE: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      JF: x0 => x0.getCoalescedEvents(),
      JG: x0 => x0.maxWidth,
      JH: x0 => x0.status,
      JI: (a, i) => a.splice(i, 1),
      JJ: x0 => new Function(x0),
      JK: x0 => x0.statusText,
      K: (s, p, i) => s.lastIndexOf(p, i),
      KB: x0 => new Int8Array(x0),
      KC: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      KD: x0 => x0.target,
      KE: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      KF: s => s.trimLeft(),
      KG: x0 => x0.minHeight,
      KH: (x0,x1) => x0.fetch(x1),
      KI: a => a.pop(),
      KJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      KK: x0 => x0.url,
      L: o => o,
      LB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmI8ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      LC: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      LD: x0 => x0.clientY,
      LE: (p, s, f) => p.then(s, (e) => f(e, e === undefined)),
      LF: s => s.toUpperCase(),
      LG: x0 => x0.minWidth,
      LH: x0 => x0.content,
      LI: x0 => new WeakRef(x0),
      LJ: (x0,x1,x2,x3) => x0.addEventListener(x1,x2,x3),
      LK: x0 => x0.status,
      M: o => {
        if (o === undefined || o === null) return 0;
        if (typeof o === 'number') return 1;
        return 2;
      },
      MB: x0 => new Uint8Array(x0),
      MC: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      MD: x0 => x0.clientX,
      ME: (o, i) => o[i],
      MF: x0 => x0.pop(),
      MG: (x0,x1) => x0.removeProperty(x1),
      MH: x0 => x0.document,
      MI: x0 => x0.deref(),
      MJ: (x0,x1,x2,x3) => x0.removeEventListener(x1,x2,x3),
      MK: x0 => x0.getReader(),
      N: x0 => x0.index,
      NB: x0 => new Uint8ClampedArray(x0),
      NC: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      ND: (x0,x1,x2) => x0.addEventListener(x1,x2),
      NE: o => o.length,
      NF: x0 => x0.flags,
      NG: (x0,x1) => x0.add(x1),
      NH: () => typeof dartUseDateNowForTicks !== "undefined",
      NI: () => globalThis.WeakRef,
      NJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      NK: x0 => x0.read(),
      O: o => o === undefined,
      OB: x0 => new Int16Array(x0),
      OC: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      OD: (x0,x1,x2) => x0.setAttribute(x1,x2),
      OE: o => {
        if (o === undefined) return 1;
        var type = typeof o;
        if (type === 'boolean') return 2;
        if (type === 'number') return 3;
        if (type === 'string') return 4;
        if (o instanceof Array) return 5;
        if (ArrayBuffer.isView(o)) {
          if (o instanceof Int8Array) return 6;
          if (o instanceof Uint8Array) return 7;
          if (o instanceof Uint8ClampedArray) return 8;
          if (o instanceof Int16Array) return 9;
          if (o instanceof Uint16Array) return 10;
          if (o instanceof Int32Array) return 11;
          if (o instanceof Uint32Array) return 12;
          if (o instanceof Float32Array) return 13;
          if (o instanceof Float64Array) return 14;
          if (o instanceof DataView) return 15;
        }
        if (o instanceof ArrayBuffer) return 16;
        // Feature check for `SharedArrayBuffer` before doing a type-check.
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
            return 17;
        }
        if (o instanceof Promise) return 18;
        return 19;
      },
      OF: (x0,x1) => x0.error(x1),
      OG: x0 => x0.data,
      OH: () => Date.now(),
      OI: (o, offsetInBytes, lengthInBytes) => {
        var dst = new ArrayBuffer(lengthInBytes);
        new Uint8Array(dst).set(new Uint8Array(o, offsetInBytes, lengthInBytes));
        return new DataView(dst);
      },
      OJ: x0 => x0.head,
      OK: x0 => x0.value,
      P: (x0,x1) => x0.exec(x1),
      PB: x0 => new Uint16Array(x0),
      PC: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      PD: (x0,x1) => x0.closest(x1),
      PE: x0 => x0.language,
      PF: () => globalThis.console,
      PG: (x0,x1) => x0.removeAttribute(x1),
      PH: () => 1000 * performance.now(),
      PI: (a, s, e) => a.slice(s, e),
      PJ: () => globalThis.document,
      PK: x0 => x0.done,
      Q: (x0,x1) => { x0.lastIndex = x1 },
      QB: x0 => new Int32Array(x0),
      QC: (x0,x1) => x0.querySelector(x1),
      QD: (ms, c) =>
      setTimeout(() => dartInstance.exports.$invokeCallback(c),ms),
      QE: (x0,x1,x2,x3) => x0.register(x1,x2,x3),
      QF: s => s.trimRight(),
      QG: (x0,x1) => { x0.value = x1 },
      QH: (x0,x1) => x0.decode(x1),
      QI: (x0,x1) => x0.error(x1),
      QJ: (x0,x1) => { x0.src = x1 },
      QK: x0 => x0.body,
      R: o => o,
      RB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmI32ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      RC: (x0,x1) => x0.item(x1),
      RD: (handle) => clearTimeout(handle),
      RE: () => globalThis.window.FinalizationRegistry,
      RF: x0 => x0.blur(),
      RG: (x0,x1) => { x0.value = x1 },
      RH: (x0,x1,x2) => x0.slice(x1,x2),
      RI: () => globalThis.console,
      RJ: (x0,x1) => x0.createElement(x1),
      RK: x0 => x0.headers,
      S: (s, m) => {
        try {
          return new RegExp(s, m);
        } catch (e) {
          return String(e);
        }
      },
      SB: x0 => new Uint32Array(x0),
      SC: x0 => x0.length,
      SD: x0 => x0.maxTouchPoints,
      SE: x0 => new window.FinalizationRegistry(x0),
      SF: (x0,x1) => x0.setPointerCapture(x1),
      SG: x0 => x0.value,
      SH: x0 => new Uint8Array(x0),
      SI: () => new MessageChannel(),
      SJ: (x0,x1) => x0.warn(x1),
      SK: x0 => x0.signal,
      T: (string, times) => string.repeat(times),
      TB: x0 => new Float32Array(x0),
      TC: (x0,x1) => x0.querySelectorAll(x1),
      TD: x0 => x0.platform,
      TE: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      TF: x0 => x0.button,
      TG: x0 => x0.selectionDirection,
      TH: (x0,x1) => x0.adoptText(x1),
      TI: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      TJ: () => globalThis.crossOriginIsolated,
      TK: x0 => x0.extraAssets,
      U: o => o instanceof RegExp,
      UB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmF32ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      UC: (x0,x1) => x0.getAttribute(x1),
      UD: s => new Date(s * 1000).getTimezoneOffset() * 60,
      UE: (x0,x1) => x0.unregister(x1),
      UF: (x0,x1) => x0.prepend(x1),
      UG: x0 => x0.selectionStart,
      UH: x0 => x0.first(),
      UI: x0 => x0.port2,
      UJ: (x0,x1,x2,x3,x4,x5,x6,x7,x8,x9) => x0.drawImage(x1,x2,x3,x4,x5,x6,x7,x8,x9),
      UK: x0 => x0.fontManifest,
      V: o => o,
      VB: x0 => new Float64Array(x0),
      VC: x0 => x0.remove(),
      VD: Date.now,
      VE: x0 => x0.preventDefault(),
      VF: x0 => x0.parentElement,
      VG: x0 => x0.selectionEnd,
      VH: x0 => x0.next(),
      VI: (x0,x1) => { x0.onmessage = x1 },
      VJ: (x0,x1) => x0.getContext(x1),
      VK: x0 => x0.assetManifest,
      W: o => {
        if (o === undefined || o === null) return 0;
        if (typeof o === 'boolean') return 1;
        return 2;
      },
      WB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmF64ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      WC: (x0,x1) => x0.appendChild(x1),
      WD: (x0,x1) => x0.contains(x1),
      WE: x0 => x0.parent,
      WF: x0 => x0.innerHeight,
      WG: x0 => x0.value,
      WH: x0 => x0.current(),
      WI: x0 => x0.close(),
      WJ: (x0,x1) => { x0.height = x1 },
      WK: x0 => x0.buildConfig,
      X: x0 => x0.dotAll,
      XB: x0 => new ArrayBuffer(x0),
      XC: (x0,x1) => x0.append(x1),
      XD: (decoder, codeUnits) => decoder.decode(codeUnits),
      XE: x0 => x0.timeStamp,
      XF: x0 => x0.innerWidth,
      XG: x0 => x0.selectionDirection,
      XH: (x0,x1) => new Intl.v8BreakIterator(x0,x1),
      XI: x0 => globalThis.Object.keys(x0),
      XJ: (x0,x1) => { x0.width = x1 },
      XK: x0 => x0.length,
      Y: x0 => x0.unicode,
      YB: (x0,x1,x2) => new Uint8Array(x0,x1,x2),
      YC: (x0,x1,x2,x3) => x0.setProperty(x1,x2,x3),
      YD: () => new TextDecoder("utf-8", {fatal: true}),
      YE: (x0,x1) => x0.hasAttribute(x1),
      YF: x0 => x0.height,
      YG: x0 => x0.selectionStart,
      YH: x0 => x0.v8BreakIterator,
      YI: x0 => x0.length,
      YJ: (x0,x1) => x0.transferFromImageBitmap(x1),
      YK: x0 => x0.getReader(),
      Z: x0 => x0.ignoreCase,
      ZB: (x0,x1,x2) => new DataView(x0,x1,x2),
      ZC: x0 => x0.style,
      ZD: () => new TextDecoder("utf-8", {fatal: false}),
      ZE: x0 => x0.type,
      ZF: x0 => x0.width,
      ZG: x0 => x0.selectionEnd,
      ZH: () => globalThis.Intl,
      ZI: (o) => Array.isArray(o) || o instanceof Array,
      ZJ: x0 => x0.height,
      ZK: x0 => x0.value,
      a: x0 => x0.multiline,
      aB: (o, p) => o[p],
      aC: x0 => x0.debugShowSemanticsNodes,
      aD: (a, i, v) => a[i] = v,
      aE: (x0,x1) => x0.getModifierState(x1),
      aF: x0 => x0.clientHeight,
      aG: (x0,x1) => { x0.name = x1 },
      aH: (x0,x1) => x0.segment(x1),
      aI: (o, t) => typeof o === t,
      aJ: x0 => x0.width,
      aK: x0 => x0.done,
      b: (exn) => {
        if (exn instanceof Error) {
          return exn.stack;
        } else {
          return null;
        }
      },
      bB: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      bC: (x0,x1) => x0.warn(x1),
      bD: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmI8ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      bE: x0 => x0.buttons,
      bF: x0 => x0.clientWidth,
      bG: (x0,x1) => { x0.placeholder = x1 },
      bH: x0 => x0.index,
      bI: x0 => x0.data,
      bJ: x0 => x0.rasterEndMilliseconds,
      bK: x0 => x0.read(),
      c: (x0,x1) => x0.then(x1),
      cB: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      cC: x0 => x0.console,
      cD: (s) => +s,
      cE: x0 => x0.ctrlKey,
      cF: x0 => x0.isConnected,
      cG: (x0,x1) => { x0.autocomplete = x1 },
      cH: x0 => x0.next(),
      cI: x0 => x0.port1,
      cJ: x0 => x0.rasterStartMilliseconds,
      cK: x0 => x0.body,
      d: () => globalThis.Promise.resolve(),
      dB: o => o.byteOffset,
      dC: () => globalThis.window,
      dD: s => {
        if (!/^\s*[+-]?(?:Infinity|NaN|(?:\.\d+|\d+(?:\.\d*)?)(?:[eE][+-]?\d+)?)\s*$/.test(s)) {
          return NaN;
        }
        return parseFloat(s);
      },
      dE: x0 => x0.getBoundingClientRect(),
      dF: x0 => x0.head,
      dG: (x0,x1) => { x0.type = x1 },
      dH: x0 => x0.value,
      dI: (o, p, v) => o[p] = v,
      dJ: x0 => x0.imageBitmaps,
      dK: (x0,x1) => new OffscreenCanvas(x0,x1),
      e: (c) =>
      queueMicrotask(() => dartInstance.exports.$invokeCallback(c)),
      eB: o => o.buffer,
      eC: (o, c) => o instanceof c,
      eD: s => s.trim(),
      eE: x0 => x0.y,
      eF: (x0,x1) => { x0.content = x1 },
      eG: (x0,x1) => { x0.name = x1 },
      eH: x0 => x0.done,
      eI: (x0,x1) => new SharedWorker(x0,x1),
      eJ: x0 => x0.canvasKitMaximumSurfaces,
      eK: x0 => x0.assetBase,
      f: (x0,x1) => x0.didCreateEngineInitializer(x1),
      fB: Function.prototype.call.bind(DataView.prototype.getUint8),
      fC: (x0,x1) => x0[x1],
      fD: x0 => x0.classList,
      fE: x0 => x0.x,
      fF: (x0,x1) => { x0.name = x1 },
      fG: (x0,x1) => { x0.placeholder = x1 },
      fH: (o, m, a) => o[m].apply(o, a),
      fI: x0 => new Worker(x0),
      fJ: x0 => x0.cancel(),
      fK: x0 => x0.loader,
      g: (x0,x1) => ({initializeEngine: x0,autoStart: x1}),
      gB: (b, o) => new DataView(b, o),
      gC: x0 => x0.length,
      gD: x0 => x0.relatedTarget,
      gE: x0 => x0.top,
      gF: (x0,x1) => x0.removeChild(x1),
      gG: (x0,x1) => { x0.scrollTop = x1 },
      gH: x0 => x0.iterator,
      gI: (x0,x1,x2) => x0.postMessage(x1,x2),
      gJ: x0 => x0.name,
      gK: () => globalThis._flutter,
      h: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      hB: (b, o, l) => new DataView(b, o, l),
      hC: (string, token) => string.split(token),
      hD: x0 => x0.hasFocus(),
      hE: x0 => x0.left,
      hF: x0 => x0.firstChild,
      hG: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      hH: () => globalThis.Symbol,
      hI: (x0,x1) => { x0.onerror = x1 },
      hJ: x0 => x0.hostElement,
      i: (wasmFunction,f) => finalizeWrapper(f, function() { return wasmFunction(f,arguments.length) }),
      iB: Function.prototype.call.bind(DataView.prototype.getFloat64),
      iC: (a, i) => a[i],
      iD: x0 => x0.shiftKey,
      iE: x0 => x0.scrollTop,
      iF: x0 => x0.viewConstraints,
      iG: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      iH: (x0,x1) => new Intl.Segmenter(x0,x1),
      iI: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      iJ: x0 => x0.location,
      j: x0 => new Promise(x0),
      jB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      jC: a => a.length,
      jD: x0 => x0.body,
      jE: x0 => x0.offsetTop,
      jF: x0 => x0.hostElement,
      jG: s => {
        if (/[[\]{}()*+?.\\^$|]/.test(s)) {
            s = s.replace(/[[\]{}()*+?.\\^$|]/g, '\\$&');
        }
        return s;
      },
      jH: x0 => x0.Segmenter,
      jI: (x0,x1,x2) => x0.postMessage(x1,x2),
      jJ: (x0,x1) => x0.getModifierState(x1),
      k: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      kB: Function.prototype.call.bind(DataView.prototype.setFloat64),
      kC: o => o instanceof Array,
      kD: x0 => x0.visibilityState,
      kE: x0 => x0.scrollLeft,
      kF: x0 => ({runApp: x0}),
      kG: x0 => x0.keyCode,
      kH: x0 => x0.buffer,
      kI: x0 => x0.port,
      kJ: x0 => x0.metaKey,
      l: (x0,x1,x2) => x0.call(x1,x2),
      lB: (t, s) => t.set(s),
      lC: (x0,x1) => x0.test(x1),
      lD: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      lE: x0 => x0.offsetLeft,
      lF: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      lG: (x0,x1) => x0.scrollIntoView(x1),
      lH: x0 => x0.wasmMemory,
      lI: (x0,x1) => { x0.onerror = x1 },
      lJ: x0 => x0.altKey,
      m: (constructor, args) => {
        const factoryFunction = constructor.bind.apply(
            constructor, [null, ...args]);
        return new factoryFunction();
      },
      mB: Function.prototype.call.bind(DataView.prototype.setFloat32),
      mC: x0 => x0.userAgent,
      mD: x0 => x0.disconnect(),
      mE: x0 => x0.offsetParent,
      mF: (o, start, length) => new BigInt64Array(o.buffer, o.byteOffset + start, length),
      mG: x0 => x0.multiViewEnabled,
      mH: () => globalThis.window._flutter_skwasmInstance,
      mI: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      mJ: x0 => x0.ctrlKey,
      n: x0 => new Array(x0),
      nB: Function.prototype.call.bind(DataView.prototype.getFloat32),
      nC: x0 => x0.navigator,
      nD: x0 => new Intl.Locale(x0),
      nE: x0 => x0.offsetY,
      nF: Function.prototype.call.bind(DataView.prototype.getBigInt64),
      nG: (x0,x1) => x0.replaceWith(x1),
      nH: () => new TextDecoder(),
      nI: (x0,x1,x2,x3,x4) => x0.frb_pde_ffi_dispatcher_sync(x1,x2,x3,x4),
      nJ: x0 => x0.isComposing,
      o: o => [o],
      oB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      oC: Function.prototype.call.bind(String.prototype.toLowerCase),
      oD: x0 => x0.region,
      oE: x0 => x0.offsetX,
      oF: Function.prototype.call.bind(DataView.prototype.setBigInt64),
      oG: (x0,x1) => { x0.className = x1 },
      oH: (map, o, v) => map.set(o, v),
      oI: () => globalThis.window,
      oJ: x0 => x0.code,
      p: (o0, o1) => [o0, o1],
      pB: Function.prototype.call.bind(DataView.prototype.getUint32),
      pC: Object.is,
      pD: x0 => x0.script,
      pE: (o, p, r) => o.replace(p, () => r),
      pF: o => o.byteLength,
      pG: (x0,x1) => { x0.tabIndex = x1 },
      pH: (map, o) => map.get(o),
      pI: (x0,x1) => x0.unregister(x1),
      pJ: x0 => x0.repeat,
      q: (o0, o1, o2) => [o0, o1, o2],
      qB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      qC: x0 => x0.vendor,
      qD: x0 => x0.language,
      qE: (o, p, r) => o.replaceAll(p, () => r),
      qF: (x0,x1,x2,x3) => x0.pushState(x1,x2,x3),
      qG: (x0,x1) => { x0.action = x1 },
      qH: () => new WeakMap(),
      qI: x0 => new FinalizationRegistry(x0),
      qJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      r: (o0, o1, o2, o3) => [o0, o1, o2, o3],
      rB: Function.prototype.call.bind(DataView.prototype.getInt32),
      rC: (x0,x1) => x0.createTextNode(x1),
      rD: x0 => x0.languages,
      rE: x0 => x0.deltaMode,
      rF: x0 => x0.history,
      rG: (x0,x1) => { x0.method = x1 },
      rH: x0 => x0.debugSkipFontRetryDelay,
      rI: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      rJ: x0 => x0.userAgent,
      s: (x0,x1,x2) => { x0[x1] = x2 },
      sB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      sC: (x0,x1) => { x0.id = x1 },
      sD: (x0,x1) => x0.observe(x1),
      sE: x0 => x0.deltaY,
      sF: x0 => x0.search,
      sG: (x0,x1) => { x0.noValidate = x1 },
      sH: (x0,x1,x2) => x0.set(x1,x2),
      sI: () => globalThis.FinalizationRegistry,
      sJ: x0 => x0.navigator,
      t: (o, p) => o[p],
      tB: Function.prototype.call.bind(DataView.prototype.getUint16),
      tC: (x0,x1) => { x0.nonce = x1 },
      tD: x0 => new ResizeObserver(x0),
      tE: x0 => x0.deltaX,
      tF: x0 => x0.location,
      tG: x0 => x0.click(),
      tH: x0 => x0.fontFallbackBaseUrl,
      tI: (x0,x1,x2,x3) => x0.register(x1,x2,x3),
      tJ: (x0,x1) => x0.getItem(x1),
      u: () => globalThis,
      uB: o => o instanceof Uint16Array,
      uC: x0 => x0.nonce,
      uD: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      uE: x0 => x0.wheelDeltaY,
      uF: x0 => x0.pathname,
      uG: (x0,x1) => x0.getElementsByClassName(x1),
      uH: (handle) => clearInterval(handle),
      uI: (x0,x1) => x0.rust_arc_decrement_strong_count_RustOpaque_flutter_rust_bridgefor_generatedRustAutoOpaqueInnerDrillCollection(x1),
      uJ: x0 => x0.localStorage,
      v: (x0,x1) => ({addView: x0,removeView: x1}),
      vB: Function.prototype.call.bind(DataView.prototype.getInt16),
      vC: () => globalThis.window.flutterConfiguration,
      vD: (x0,x1) => x0.getPropertyValue(x1),
      vE: x0 => x0.wheelDeltaX,
      vF: (x0,x1,x2,x3) => x0.replaceState(x1,x2,x3),
      vG: (x0,x1) => x0.dispatchEvent(x1),
      vH: (ms, c) =>
      setInterval(() => dartInstance.exports.$invokeCallback(c), ms),
      vI: () => globalThis.wasm_bindgen,
      vJ: (x0,x1) => x0.key(x1),
      w: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      wB: o => o instanceof Int16Array,
      wC: (x0,x1) => x0.attachShadow(x1),
      wD: x0 => globalThis.parseFloat(x0),
      wE: x0 => x0.bottom,
      wF: o => Object.keys(o),
      wG: (x0,x1) => x0.createEvent(x1),
      wH: () => Date.now(),
      wI: (x0,x1) => x0.rust_arc_increment_strong_count_RustOpaque_flutter_rust_bridgefor_generatedRustAutoOpaqueInnerDrillCollection(x1),
      wJ: x0 => x0.length,
      x: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      xB: o => o instanceof Uint8ClampedArray,
      xC: (x0,x1) => x0.createElement(x1),
      xD: (x0,x1) => x0.getComputedStyle(x1),
      xE: x0 => x0.right,
      xF: o => {
        const proto = Object.getPrototypeOf(o);
        return proto === Object.prototype || proto === null;
      },
      xG: (x0,x1,x2,x3) => x0.initEvent(x1,x2,x3),
      xH: (x0,x1,x2) => x0.insertBefore(x1,x2),
      xI: (x0,x1) => x0.rust_arc_decrement_strong_count_RustOpaque_flutter_rust_bridgefor_generatedRustAutoOpaqueInnerDiagnostics(x1),
      xJ: (x0,x1,x2) => x0.setItem(x1,x2),
      y: (l, r) => l === r,
      yB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      yC: x0 => x0.scale,
      yD: x0 => x0.documentElement,
      yE: x0 => x0.clientY,
      yF: x0 => x0.state,
      yG: x0 => x0.readText(),
      yH: x0 => x0.id,
      yI: (x0,x1) => x0.rust_arc_increment_strong_count_RustOpaque_flutter_rust_bridgefor_generatedRustAutoOpaqueInnerDiagnostics(x1),
      yJ: x0 => x0.baseURI,
      z: x0 => x0.random(),
      zB: Function.prototype.call.bind(DataView.prototype.setInt32),
      zC: x0 => x0.visualViewport,
      zD: (x0,x1) => x0.get(x1),
      zE: x0 => x0.clientX,
      zF: x0 => x0.hash,
      zG: x0 => x0.clipboard,
      zH: x0 => x0.offsetHeight,
      zI: (x0,x1) => x0.rust_arc_decrement_strong_count_RustOpaque_flutter_rust_bridgefor_generatedRustAutoOpaqueInnerSqlDrill(x1),
      zJ: x0 => x0.document,

    };

    const baseImports = {
      _: dart2wasm,
      Math: Math,
      Date: Date,
      Object: Object,
      Array: Array,
      Reflect: Reflect,
      WebAssembly: {
        JSTag: WebAssembly.JSTag,
      },
      "": new Proxy({}, { get(_, prop) { return prop; } }),

    };

    

    dartInstance = await WebAssembly.instantiate(this.module, {
      ...baseImports,
      ...additionalImports,
      
    });

    return new InstantiatedApp(this, dartInstance);
  }
}

class InstantiatedApp {
  constructor(compiledApp, instantiatedModule) {
    this.compiledApp = compiledApp;
    this.instantiatedModule = instantiatedModule;
  }

  // Call the main function with the given arguments.
  invokeMain(...args) {
    this.instantiatedModule.exports.$invokeMain(args);
  }
}
