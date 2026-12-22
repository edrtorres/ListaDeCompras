// Lista de compras · animaciones de la página web.
// Todo respeta "reducir movimiento": si la persona lo tiene activo, la página queda quieta.
(() => {
  const quieto = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  const raiz = document.documentElement;

  // ---------- Mostrar bloques al entrar en pantalla ----------
  const alAparecer = (elementos, accion, umbral = 0.12) => {
    if (!("IntersectionObserver" in window)) {
      elementos.forEach(accion);
      return;
    }
    const observador = new IntersectionObserver((entradas) => {
      entradas.forEach((entrada) => {
        if (entrada.isIntersecting) {
          accion(entrada.target);
          observador.unobserve(entrada.target);
        }
      });
    }, { threshold: umbral });
    elementos.forEach((e) => observador.observe(e));
  };
  alAparecer(document.querySelectorAll(".revelar, .pasos"), (e) => e.classList.add("visible"));

  // ---------- Montos que cuentan hasta su valor ----------
  const formato = new Intl.NumberFormat("en-US", { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  const contar = (elemento) => {
    const final = Number(elemento.dataset.contar);
    if (quieto || !final) return;
    const duracion = 1400;
    let inicio = null;
    const paso = (ahora) => {
      inicio ??= ahora;
      const t = Math.min((ahora - inicio) / duracion, 1);
      const suave = 1 - Math.pow(1 - t, 3);
      elemento.textContent = "L " + formato.format(final * suave);
      if (t < 1) requestAnimationFrame(paso);
    };
    requestAnimationFrame(paso);
  };
  alAparecer(document.querySelectorAll("[data-contar]"), contar, 0.6);

  // ---------- Barra de avance de lectura y barra superior compacta ----------
  const barra = document.querySelector("header.barra");
  let pendiente = false;
  const alDesplazar = () => {
    pendiente = false;
    const alto = raiz.scrollHeight - raiz.clientHeight;
    raiz.style.setProperty("--avance", alto > 0 ? (raiz.scrollTop / alto).toFixed(4) : 0);
    barra?.classList.toggle("compacta", raiz.scrollTop > 12);
  };
  window.addEventListener("scroll", () => {
    if (!pendiente) {
      pendiente = true;
      requestAnimationFrame(alDesplazar);
    }
  }, { passive: true });
  alDesplazar();

  // ---------- Menú: marca la sección que se está viendo ----------
  const enlaces = [...document.querySelectorAll("nav a[href^='#']")];
  if ("IntersectionObserver" in window && enlaces.length) {
    const marcar = new IntersectionObserver((entradas) => {
      entradas.forEach((entrada) => {
        if (!entrada.isIntersecting) return;
        enlaces.forEach((a) => {
          if (a.getAttribute("href") === "#" + entrada.target.id) a.setAttribute("aria-current", "true");
          else a.removeAttribute("aria-current");
        });
      });
    }, { rootMargin: "-45% 0px -50% 0px" });
    enlaces.forEach((a) => {
      const destino = document.querySelector(a.getAttribute("href"));
      if (destino) marcar.observe(destino);
    });
  }

  // ---------- Teléfonos de la portada que siguen al puntero ----------
  const escena = document.querySelector("[data-inclinar]");
  if (escena && !quieto && window.matchMedia("(pointer: fine)").matches) {
    const portada = escena.closest(".portada") ?? escena;
    portada.addEventListener("pointermove", (evento) => {
      const caja = escena.getBoundingClientRect();
      const x = (evento.clientX - caja.left) / caja.width - 0.5;
      const y = (evento.clientY - caja.top) / caja.height - 0.5;
      escena.style.setProperty("--gx", (x * 14).toFixed(2) + "deg");
      escena.style.setProperty("--gy", (-y * 10).toFixed(2) + "deg");
    });
    portada.addEventListener("pointerleave", () => {
      escena.style.setProperty("--gx", "0deg");
      escena.style.setProperty("--gy", "0deg");
    });
  }

  // ---------- Interruptores claro/oscuro y español/inglés ----------
  document.querySelectorAll("[data-alternar]").forEach((tarjeta) => {
    const botones = [...tarjeta.querySelectorAll(".interruptor button")];
    let automatico = null;
    const elegir = (indice) => {
      tarjeta.classList.toggle("segunda", indice === 1);
      botones.forEach((b, i) => b.setAttribute("aria-pressed", String(i === indice)));
    };
    botones.forEach((boton, i) => boton.addEventListener("click", () => {
      clearInterval(automatico);
      automatico = null;
      elegir(i);
    }));
    // Mientras nadie lo toque, alterna solo cada pocos segundos.
    if (!quieto && "IntersectionObserver" in window) {
      let detenido = false;
      botones.forEach((b) => b.addEventListener("click", () => { detenido = true; }));
      new IntersectionObserver(([entrada]) => {
        clearInterval(automatico);
        automatico = null;
        if (entrada.isIntersecting && !detenido) {
          automatico = setInterval(() => elegir(tarjeta.classList.contains("segunda") ? 0 : 1), 3200);
        }
      }, { threshold: 0.5 }).observe(tarjeta);
    }
  });

  // ---------- Preguntas frecuentes que se abren suave ----------
  if (!quieto && "animate" in Element.prototype) {
    document.querySelectorAll(".preguntas details").forEach((detalle) => {
      const resumen = detalle.querySelector("summary");
      let animacion = null;
      resumen.addEventListener("click", (evento) => {
        evento.preventDefault();
        animacion?.cancel();
        const borde = detalle.offsetHeight - detalle.clientHeight;
        const cerrado = resumen.offsetHeight + borde + "px";
        const desde = detalle.offsetHeight + "px";
        const abrir = !detalle.open;
        if (abrir) detalle.open = true;
        const hasta = abrir ? detalle.scrollHeight + borde + "px" : cerrado;
        detalle.style.overflow = "hidden";
        animacion = detalle.animate({ height: [desde, hasta] }, { duration: 320, easing: "cubic-bezier(.2,.7,.2,1)" });
        animacion.onfinish = () => {
          if (!abrir) detalle.open = false;
          detalle.style.overflow = "";
          animacion = null;
        };
      });
    });
  }
})();
