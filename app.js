(() => {
  'use strict';
  const config = window.AP_SITES;
  document.querySelector('#about-text').textContent = config.sobre;
  document.querySelectorAll('[data-email]').forEach(a => { a.href = 'mailto:' + config.email; a.textContent = config.email; });
  document.querySelectorAll('[data-whatsapp]').forEach(a => { a.href = 'https://wa.me/' + config.whatsapp + '?text=' + encodeURIComponent('Olá! Gostaria de conversar sobre um projeto com a AP Sites.'); });
  document.querySelectorAll('[data-phone]').forEach(e => e.textContent = config.whatsappExibicao);
  document.querySelector('#year').textContent = new Date().getFullYear();
  const menu = document.querySelector('.menu-toggle'), nav = document.querySelector('#menu');
  const closeMenu = () => { nav.classList.remove('open'); menu.setAttribute('aria-expanded','false'); menu.setAttribute('aria-label','Abrir menu'); };
  menu.addEventListener('click', () => { const open = nav.classList.toggle('open'); menu.setAttribute('aria-expanded',String(open)); menu.setAttribute('aria-label',open ? 'Fechar menu' : 'Abrir menu'); });
  nav.querySelectorAll('a').forEach(a => a.addEventListener('click',closeMenu));
  document.addEventListener('click', e => { if (!e.target.closest('.nav-wrap')) closeMenu(); });
  document.addEventListener('keydown', e => { if (e.key==='Escape' && nav.classList.contains('open')) { closeMenu(); menu.focus(); } });
  const grid = document.querySelector('#projects');
  const comingSoon = document.querySelector('#portfolio-coming-soon');
  const projectCount = document.querySelector('#project-count');
  const filters = document.querySelectorAll('[data-filter]');
  filters.forEach(button => button.addEventListener('click', () => {
    const showProjects = ['Todos', 'Sites'].includes(button.dataset.filter);
    filters.forEach(filter => filter.setAttribute('aria-pressed', String(filter === button)));
    grid.style.display = showProjects ? '' : 'none';
    comingSoon.hidden = showProjects;
    projectCount.hidden = !showProjects;
  }));
  document.querySelectorAll('[data-service]').forEach(a=>a.addEventListener('click',()=>document.querySelector('#service-select').value=a.dataset.service));
  const form=document.querySelector('#contact-form'), status=document.querySelector('#form-status'), fallback=document.querySelector('#email-fallback');
  const prepareEmail = () => {
    const data=new FormData(form);
    const body=`Nome: ${data.get('nome')}\nE-mail: ${data.get('email')}\nWhatsApp: ${data.get('telefone')||'Não informado'}\nServiço: ${data.get('servico')}\n\n${data.get('mensagem')}`;
    fallback.href=`mailto:${config.email}?subject=${encodeURIComponent('Contato AP Sites — '+data.get('servico'))}&body=${encodeURIComponent(body)}`;
    fallback.hidden=false;
  };
  document.querySelector('#prepare-email').addEventListener('click',()=>{ if (!form.reportValidity()) return; prepareEmail(); status.textContent='Mensagem preparada. Abra seu aplicativo de e-mail pelo link abaixo e confirme o envio por lá.'; });
  form.addEventListener('submit',async e=>{
    e.preventDefault(); if (!form.reportValidity()) return;
    if (form.elements.website.value) { status.textContent='Não foi possível enviar a mensagem.'; return; }
    const button=form.querySelector('[type=submit]'); button.disabled=true; fallback.hidden=true; status.textContent='Enviando sua mensagem…';
    const controller=new AbortController(), timeout=setTimeout(()=>controller.abort(),20000);
    try {
      const response=await fetch('enviar.asp',{method:'POST',body:new URLSearchParams(new FormData(form)),signal:controller.signal,headers:{'Accept':'application/json'}});
      const result=await response.json();
      if (response.ok && result.ok) { status.textContent='Mensagem enviada. Obrigado pelo contato!'; form.reset(); }
      else if (response.status===503) { prepareEmail(); status.textContent='O envio direto ainda aguarda configuração. Sua mensagem não foi enviada. Use o link abaixo para enviar pelo seu aplicativo de e-mail ou fale pelo WhatsApp.'; }
      else { status.textContent=result.message || 'Não foi possível enviar. Revise os campos ou tente pelo WhatsApp.'; }
    } catch { prepareEmail(); status.textContent='Não foi possível confirmar o envio. Você pode abrir sua mensagem no aplicativo de e-mail ou falar pelo WhatsApp.'; }
    finally { clearTimeout(timeout); button.disabled=false; }
  });
})();
