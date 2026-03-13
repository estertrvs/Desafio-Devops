const captionInput = document.getElementById('caption');
const saveBtn = document.getElementById('saveBtn');
const items = document.getElementById('items');

function formatNow(){
  const d = new Date();
  return d.toLocaleString('pt-BR', { hour12:false });
}

function createCard(text, timestamp){
  const el = document.createElement('div');
  el.className = 'item';
  const t = document.createElement('time');
  t.textContent = timestamp;
  const p = document.createElement('p');
  p.textContent = text || '(sem legenda)';
  el.appendChild(t);
  el.appendChild(p);
  return el;
}

function load(){
  const data = JSON.parse(localStorage.getItem('moments') || '[]');
  items.innerHTML = '';
  if(data.length === 0){
    items.innerHTML = '<div class="empty">Nenhum momento salvo. Crie o primeiro!</div>';
    return;
  }
  data.slice().reverse().forEach(m => items.appendChild(createCard(m.text, m.time)));
}

saveBtn.addEventListener('click', () => {
  const text = captionInput.value.trim();
  const time = formatNow();
  const arr = JSON.parse(localStorage.getItem('moments') || '[]');
  arr.push({ text, time });
  localStorage.setItem('moments', JSON.stringify(arr));
  captionInput.value = '';
  load();
});

window.addEventListener('DOMContentLoaded', load);
