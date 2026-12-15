/* =====================================================================
   DESIGN DE ENTREGA — ajudantes (sem bibliotecas)
   Uso: inclua este arquivo numa tag script (por link ou colado na página)
   e depois chame DE.iniciar(). Não escreva a tag de fechamento de script
   dentro de comentários: ao colar na página ela encerraria o script.
   ===================================================================== */
window.DE = (function () {
  const STOP = new Set(["tecnico","técnico","em","de","da","do","das","dos","e","a","o","para","curso","qualificacao","qualificação","profissional","aprendizagem","assistente","auxiliar"]);
  const GRADS = [["#2A7BDA","#0B4C99"],["#F7A63F","#D9740A"],["#29B3A2","#0B7F72"],["#8B6CF5","#5B3FD1"],["#EF6A5A","#C23B2C"],["#3FB57A","#1E7F4E"],["#4BA8D8","#1C6F9E"],["#D9609F","#A8326E"]];
  const PESSOAS = ["#2A7BDA","#D9740A","#0B7F72","#6E4FE0","#C23B2C","#1E7F4E","#1C6F9E","#A8326E"];
  const hash = v => { let h = 0; for (const ch of String(v)) h = (h * 31 + ch.charCodeAt(0)) >>> 0; return h; };
  const palavras = t => String(t || "").trim().split(/\s+/).filter(x => x && !STOP.has(x.toLowerCase()));

  /* "Técnico em Enfermagem" → "EN"; "Segurança do Trabalho" → "ST" */
  function sigla(texto) {
    const w = palavras(texto);
    if (!w.length) return String(texto || "?").trim().slice(0, 2).toUpperCase();
    return (w.length > 1 ? w[0][0] + w[1][0] : w[0].slice(0, 2)).toUpperCase();
  }
  /* "Ana Carolina dos Santos" → "AS" */
  function iniciais(nome) {
    const w = palavras(nome);
    if (!w.length) return "?";
    return (w.length > 1 ? w[0][0] + w[w.length - 1][0] : w[0].slice(0, 2)).toUpperCase();
  }
  /* o mesmo texto sempre recebe a mesma cor */
  const gradiente = texto => { const g = GRADS[hash(texto) % GRADS.length]; return `--g1:${g[0]};--g2:${g[1]}`; };
  const corPessoa = nome => PESSOAS[hash(nome) % PESSOAS.length];
  const pct = (v, t) => (t ? Math.round((v / t) * 100) : 0);

  /* aplica uma porcentagem a um cartão: anel, número, barra e preenchimento diagonal */
  function definir(el, p) {
    p = Math.max(0, Math.min(100, Number(p) || 0));
    el.dataset.p = p;
    el.querySelectorAll(".de-anel").forEach(a => {
      a.style.setProperty("--v", p);
      const b = a.querySelector("b"); if (b) b.textContent = p + "%";
    });
    el.querySelectorAll(".de-bar>i").forEach(i => (i.style.width = p + "%"));
    /* 36% chega a ~70% do cartão; 100% cobre o cartão inteiro */
    el.querySelectorAll(".de-enche").forEach(f => f.style.setProperty("--p2", (p * 1.95).toFixed(1) + "%"));
  }

  /* lê data-p, data-sigla e data-pessoa e monta tudo; espera um quadro para as animações correrem */
  function iniciar(raiz = document) {
    raiz.querySelectorAll("[data-sigla]").forEach(s => { s.textContent = sigla(s.dataset.sigla); s.style.cssText += ";" + gradiente(s.dataset.sigla); });
    raiz.querySelectorAll("[data-pessoa]").forEach(s => { s.textContent = iniciais(s.dataset.pessoa); s.style.background = corPessoa(s.dataset.pessoa); s.title = s.dataset.pessoa; });
    const alvos = [...raiz.querySelectorAll("[data-p]")];
    requestAnimationFrame(() => requestAnimationFrame(() => alvos.forEach(el => definir(el, el.dataset.p))));
  }

  /* cartões que funcionam como filtro: um ativo por vez; clicar de novo volta ao primeiro (Todos) */
  function filtroPorCartoes(grade, aoMudar) {
    const cs = [...grade.querySelectorAll('.de-ind[role="button"]')];
    const ativar = el => {
      const val = el.getAttribute("aria-pressed") === "true" && el !== cs[0] ? cs[0] : el;
      cs.forEach(c => c.setAttribute("aria-pressed", String(c === val)));
      if (aoMudar) aoMudar(val.dataset.filtro || "");
    };
    cs.forEach(c => {
      c.tabIndex = 0;
      c.addEventListener("click", () => ativar(c));
      c.addEventListener("keydown", e => { if (e.key === "Enter" || e.key === " ") { e.preventDefault(); ativar(c); } });
    });
  }

  /* botão voltar ao topo: aparece depois de 700px, ou com filtro ativo depois de 150px */
  function topo(filtroAtivo = () => false) {
    let b = document.querySelector(".de-topo");
    if (!b) {
      b = document.createElement("button");
      b.type = "button"; b.className = "de-topo"; b.setAttribute("aria-label", "Voltar ao topo"); b.title = "Voltar ao topo";
      b.innerHTML = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 19V5M5 12l7-7 7 7"/></svg>';
      document.body.appendChild(b);
    }
    let pend = false;
    const atualizar = () => { const y = window.scrollY || document.documentElement.scrollTop; b.classList.toggle("on", y > 700 || (filtroAtivo() && y > 150)); };
    addEventListener("scroll", () => { if (pend) return; pend = true; requestAnimationFrame(() => { pend = false; atualizar(); }); }, { passive: true });
    b.addEventListener("click", () => {
      let suave = true; try { suave = !matchMedia("(prefers-reduced-motion: reduce)").matches; } catch (_) {}
      scrollTo({ top: 0, behavior: suave ? "smooth" : "auto" }); b.blur();
    });
    atualizar();
    return atualizar; /* chame de novo quando um filtro mudar */
  }

  return { sigla, iniciais, gradiente, corPessoa, pct, definir, iniciar, filtroPorCartoes, topo };
})();
