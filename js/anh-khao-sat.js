/* Bộ lọc và trình xem ảnh hoạt động cả khi mở tệp HTML trên máy. */
(function () {
  'use strict';
  const search = document.getElementById('survey-search');
  const area = document.getElementById('survey-area');
  const count = document.getElementById('survey-count');
  const empty = document.getElementById('survey-empty');
  const viewer = document.getElementById('survey-viewer');

  function normalize(value) {
    return value.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '')
      .replace(/đ/g, 'd').replace(/(\d)\.(?=[a-z0-9])/g, '$1').replace(/[^a-z0-9]+/g, ' ').trim();
  }

  const groups = Array.from(document.querySelectorAll('.survey-group'), section => ({
    section,
    photos: Array.from(section.querySelectorAll('.survey-card'), card => ({
      card,
      terms: normalize(card.textContent + ' ' + card.dataset.keywords)
    }))
  }));

  function filterPhotos() {
    const terms = normalize(search.value).split(' ').filter(Boolean);
    let total = 0;
    for (const { section, photos } of groups) {
      const selectedArea = !area.value || area.value === section.dataset.area;
      let visible = 0;
      for (const { card, terms: photoTerms } of photos) {
        card.hidden = !selectedArea || !terms.every(term => photoTerms.includes(term));
        if (!card.hidden) visible++;
      }
      section.hidden = visible === 0;
      total += visible;
    }
    count.textContent = total + ' ảnh';
    empty.hidden = total !== 0;
  }

  search.addEventListener('input', filterPhotos);
  area.addEventListener('change', filterPhotos);
  document.getElementById('survey-clear').addEventListener('click', () => {
    search.value = '';
    area.value = '';
    filterPhotos();
    search.focus();
  });
  document.getElementById('survey-filters').hidden = false;
  filterPhotos();

  document.addEventListener('click', event => {
    const link = event.target.closest('a.survey-photo');
    if (!link || !viewer.showModal || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return;
    event.preventDefault();
    const card = link.closest('.survey-card');
    const photo = document.getElementById('survey-full');
    const note = document.getElementById('survey-note');
    document.getElementById('survey-title').textContent = card.querySelector('h3').textContent;
    document.getElementById('survey-meta').textContent = card.querySelector('.survey-caption p').textContent;
    note.textContent = card.querySelector('.survey-note')?.textContent || '';
    note.hidden = !note.textContent;
    document.getElementById('survey-original').href = link.href;
    photo.alt = link.querySelector('img').alt;
    photo.src = link.href;
    viewer.showModal();
  });
  document.getElementById('survey-close').addEventListener('click', () => viewer.close());
}());
