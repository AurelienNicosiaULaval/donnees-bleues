function datasetRange(panel, update) {
  const key = panel.dataset.range;
  const stops = panel.dataset.stops.split(',').map(Number);
  const last = stops.length - 1;
  const upper = stops[last];
  const track = panel.querySelector('.dataset-track');
  const error = panel.querySelector('[data-range-error]');
  const bounds = [...panel.querySelectorAll('[data-bound]')];
  const thumbs = [...panel.querySelectorAll('[data-thumb]')];
  const format = new Intl.NumberFormat('fr-CA');
  const title = panel.closest('details').querySelector('summary').textContent.trim();
  const value = i => bounds[i].value === '' ? (i === 0 ? 0 : upper) : bounds[i].valueAsNumber;
  function sync() {
    const invalid = bounds.some(input => !input.validity.valid);
    const crossed = bounds.every(input => input.value !== '') && value(0) > value(1);
    error.hidden = !invalid && !crossed;
    if (!error.hidden) error.textContent = invalid ? 'Saisir des entiers positifs ou nuls.' : 'Le maximum doit être au moins égal au minimum.';
    bounds.forEach((input, i) => {
      input.setAttribute('aria-invalid', String(!error.hidden && (!input.validity.valid || crossed)));
      const n = value(i);
      let index = i === 0 ? stops.findIndex(stop => stop >= n) : stops.findLastIndex(stop => stop <= n);
      if (index === -1) index = i === 0 ? last : 0;
      thumbs[i].value = index;
      thumbs[i].disabled = last === 0;
      thumbs[i].setAttribute('aria-valuetext', format.format(n));
      track.style.setProperty(i === 0 ? '--low' : '--high', (last ? 100 * index / last : 0) + '%');
    });
    // À l'extrémité droite, la poignée du minimum doit pouvoir repartir vers la gauche.
    thumbs[0].style.zIndex = Number(thumbs[1].value) === last && Number(thumbs[0].value) === last ? '3' : '1';
  }
  function move(i, index) {
    const target = stops[index];
    const n = i === 0 ? Math.min(target, value(1)) : Math.max(target, value(0));
    bounds[i].value = n === (i === 0 ? 0 : upper) ? '' : String(n);
    sync();
    update();
  }
  thumbs.forEach((input, i) => input.addEventListener('input', () => move(i, Number(input.value))));
  bounds.forEach(input => input.addEventListener('input', () => { sync(); update(); }));
  track.addEventListener('pointerdown', event => {
    if (event.target.tagName === 'INPUT' || !last) return;
    const box = track.getBoundingClientRect();
    const index = Math.round(Math.max(0, Math.min(1, (event.clientX - box.left - 9) / Math.max(1, box.width - 18))) * last);
    const lo = Number(thumbs[0].value), hi = Number(thumbs[1].value);
    const i = lo === hi ? Number(index >= hi) : Number(Math.abs(index - hi) < Math.abs(index - lo));
    thumbs[i].focus();
    move(i, index);
  });
  function reset() {
    bounds.forEach(input => { input.value = ''; });
    sync();
  }
  return {
    reset,
    restore(params) {
      reset();
      const old = params.get(key) || '';
      // Les anciennes adresses utilisaient des tranches de taille prédéfinies.
      const band = old.replace(/\s/g, '').match(/^(?:Moinsde(\d+)|(\d+)à(\d+)|(\d+)etplus)$/);
      bounds[0].value = params.get(key + 'Min') || band?.[2] || band?.[4] || '';
      bounds[1].value = params.get(key + 'Max') || (band?.[1] ? String(Number(band[1]) - 1) : band?.[3] || '');
      sync();
    },
    remember(params) {
      [key, key + 'Min', key + 'Max'].forEach(name => params.delete(name));
      bounds.forEach((input, i) => { if (input.value !== '') params.set(key + (i ? 'Max' : 'Min'), input.value); });
    },
    matches(card) {
      const raw = card.dataset[key + 'Count'];
      if (!error.hidden) return false;
      if (bounds.every(input => input.value === '')) return true;
      return !!raw && Number(raw) >= value(0) && (!bounds[1].value || Number(raw) <= value(1));
    },
    chip(add) {
      const parts = bounds.map((input, i) => input.value && (i ? 'max. ' : 'min. ') + format.format(input.valueAsNumber)).filter(Boolean);
      if (parts.length) add(title + ' : ' + parts.join(', '), () => {
        reset(); update(); panel.closest('details').open = true; thumbs[0].focus();
      });
    }
  };
}

// Les mêmes filtres et tris servent aux catalogues et à la recherche commune.
document.querySelectorAll('[data-resource-catalogue]').forEach(root => {
  const query = root.querySelector('[data-query]');
  const filters = [...root.querySelectorAll('[data-filter]')];
  const cards = [...root.querySelectorAll('[data-catalogue-card]')];
  const grid = root.querySelector('[data-catalogue-results]');
  const count = root.querySelector('[data-result-count]');
  const empty = root.querySelector('[data-empty-catalogue]');
  const active = root.querySelector('[data-active-filters]');
  const sort = root.querySelector('[data-sort]');
  const normalize = value => (value || '').normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase().trim();
  const tokens = value => (value || '').split(/\|\||;/).map(term => term.trim()).filter(Boolean);
  const labels = {
    donnees: ['jeu de données', 'jeux de données'], activite: ['activité', 'activités'],
    document: ['document', 'documents'], application: ['outil ou tutoriel', 'outils et tutoriels'],
    ressource: ['ressource', 'ressources']
  };
  // Les anciens liens par auteur ou cours restent utilisables et réinitialisables.
  const legacy = {};
  if (root.dataset.resourceCatalogue === 'ressource') {
    const params = new URLSearchParams(location.search);
    for (const key of ['author', 'course']) if (params.get(key)) legacy[key] = params.get(key);
  }
  const typeChoices = [...root.querySelectorAll('[data-feature-type]')];
  const filterValue = field => field.value.trim();
  function setFilter(field, value) {
    if (field.tagName === 'SELECT') field.value = [...field.options].some(option => option.value === value) ? value : '';
    else field.value = value;
  }
  const ranges = [...root.querySelectorAll('[data-range]')].map(panel => datasetRange(panel, update));
  function restore() {
    const params = new URLSearchParams(location.search);
    query.value = params.get('query') || '';
    for (const field of filters) {
      const value = params.get(field.dataset.filter) || '';
      setFilter(field, value);
      if (filterValue(field) && field.closest('.dataset-filter')) field.closest('.dataset-filter').open = true;
    }
    const selected = new Set(params.getAll('feature'));
    if (selected.has('Mixtes')) {
      selected.add('Numériques');
      selected.add('Catégorielles');
    }
    typeChoices.forEach(field => { field.checked = selected.has(field.value); });
    ranges.forEach(range => range.restore(params));
    sort.value = [...sort.options].some(option => option.value === params.get('sort')) ? params.get('sort') : 'added';
  }
  function remember(selectedTypes) {
    const params = new URLSearchParams(location.search);
    if (root.dataset.resourceCatalogue === 'activite') params.delete('duration');
    if (root.dataset.resourceCatalogue === 'donnees') {
      params.delete('feature');
      params.delete('featureMatch');
      selectedTypes.forEach(field => params.append('feature', field.value));
      params.delete('python');
      params.delete('concept');
      params.delete('level');
    }
    params.delete('query');
    if (query.value.trim()) params.set('query', query.value.trim());
    filters.forEach(field => params.delete(field.dataset.filter));
    for (const field of filters) {
      if (filterValue(field)) params.set(field.dataset.filter, filterValue(field));
    }
    ranges.forEach(range => range.remember(params));
    params.delete('sort');
    if (sort.value !== 'added') params.set('sort', sort.value);
    for (const key of ['author', 'course']) {
      if (legacy[key]) params.set(key, legacy[key]);
      else if (root.dataset.resourceCatalogue === 'ressource') params.delete(key);
    }
    history.replaceState(null, '', location.pathname + (params.size ? '?' + params : '') + location.hash);
  }
  function addChip(label, remove) {
    const chip = document.createElement('button');
    chip.type = 'button';
    chip.textContent = `${label} ×`;
    chip.setAttribute('aria-label', `Retirer le filtre ${label}`);
    chip.addEventListener('click', remove);
    active.append(chip);
  }
  function cardMatches(card, field) {
    const value = filterValue(field);
    if (!value) return true;
    const data = card.dataset[field.dataset.filter];
    if (field.type === 'search') return tokens(data).some(term => normalize(term).includes(normalize(value)));
    return tokens(data).includes(value);
  }
  function update() {
    const words = normalize(query.value).split(/\s+/).filter(Boolean);
    const selectedTypes = typeChoices.filter(field => field.checked);
    let visible = 0;
    for (const card of cards) {
      const present = tokens(card.dataset.feature);
      const typeMatches = selectedTypes.every(field => present.includes(field.value));
      const matches = words.every(word => normalize(card.dataset.search).includes(word)) &&
        typeMatches && filters.every(field => cardMatches(card, field)) && ranges.every(range => range.matches(card)) &&
        Object.entries(legacy).every(([key, value]) => tokens(card.dataset[key]).includes(value));
      card.hidden = !matches;
      visible += Number(matches);
    }
    count.textContent = `${visible} ${labels[root.dataset.resourceCatalogue][visible === 1 ? 0 : 1]} sur ${cards.length}`;
    empty.hidden = visible !== 0;
    if (root.dataset.resourceCatalogue === 'activite' && !visible) {
      const level = filters.find(field => field.dataset.filter === 'level');
      const undocumented = level.value && !cards.some(card => tokens(card.dataset.level).includes(level.value));
      empty.textContent = undocumented
        ? 'Aucune activité n’a encore été associée à ce niveau d’enseignement.'
        : 'Aucune activité ne correspond aux filtres actuels.';
    }
    active.replaceChildren();
    filters.filter(field => filterValue(field)).forEach(field => {
      const group = field.closest('.dataset-filter');
      const title = group?.querySelector('summary').textContent.trim();
      const label = field.selectedOptions ? field.selectedOptions[0].textContent : filterValue(field);
      addChip(title ? title + ' : ' + label : label, () => {
        setFilter(field, ''); update(); if (group) group.open = true; field.focus();
      });
    });
    selectedTypes.forEach(field => addChip(field.labels[0].textContent.trim(), () => {
      field.checked = false;
      update();
      field.closest('details').open = true;
      field.focus();
    }));
    ranges.forEach(range => range.chip(addChip));
    Object.entries(legacy).forEach(([key, value]) => {
      addChip(value, () => { delete legacy[key]; update(); query.focus(); });
    });
    const byTitle = (a, b) => a.dataset.title.localeCompare(b.dataset.title, 'fr', { numeric: true });
    function compare(a, b) {
      if (sort.value === 'title-desc') return byTitle(b, a);
      if (sort.value === 'title') return byTitle(a, b);
      const key = sort.value === 'updated' ? 'dateUpdated' : sort.value.startsWith('duration') ? 'minutes' : 'dateAdded';
      const first = key === 'minutes' ? Number(a.dataset[key]) : Date.parse(a.dataset[key]);
      const second = key === 'minutes' ? Number(b.dataset[key]) : Date.parse(b.dataset[key]);
      // Une valeur manquante reste en fin de liste quel que soit le sens du tri.
      if (!Number.isFinite(first)) return Number.isFinite(second) ? 1 : byTitle(a, b);
      if (!Number.isFinite(second)) return -1;
      const delta = sort.value === 'duration' ? first - second : second - first;
      return delta || byTitle(a, b);
    }
    cards.slice().sort(compare).forEach(card => grid.append(card));
    remember(selectedTypes);
  }
  query.addEventListener('input', update);
  filters.forEach(field => field.addEventListener(['search', 'number'].includes(field.type) ? 'input' : 'change', update));
  typeChoices.forEach(field => field.addEventListener('change', update));
  sort.addEventListener('change', update);
  root.querySelector('[data-reset]').addEventListener('click', () => {
    query.value = '';
    filters.forEach(field => setFilter(field, ''));
    typeChoices.forEach(field => { field.checked = false; });
    ranges.forEach(range => range.reset());
    Object.keys(legacy).forEach(key => { delete legacy[key]; });
    sort.value = 'added';
    update();
    query.focus();
  });
  const narrow = window.matchMedia('(max-width: 650px)');
  const panel = root.querySelector('.catalogue-filter-panel');
  if (narrow.matches) panel.open = false;
  if (root.dataset.resourceCatalogue === 'activite') {
    narrow.addEventListener('change', event => { panel.open = !event.matches; });
  }
  restore();
  update();
});
