/* Tra cứu được cả khi mở trực tiếp tệp HTML, không cần kết nối máy chủ. */
(function () {
  'use strict';
  const query = document.getElementById('room-query');
  const building = document.getElementById('room-building');
  const floor = document.getElementById('room-floor');
  const count = document.getElementById('room-count');
  const empty = document.getElementById('room-empty');
  const reset = document.getElementById('room-reset');

  function normalize(value) {
    return value.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '')
      .replace(/đ/g, 'd').replace(/(\d)\.(?=[0-9a-z])/g, '$1')
      .replace(/[^a-z0-9]+/g, ' ').trim();
  }

  const groups = Array.from(document.querySelectorAll('details.room-building'), element => ({
    element,
    code: element.dataset.building.toLowerCase(),
    tally: element.querySelector('.room-tally'),
    floors: Array.from(element.querySelectorAll('.room-floor'), section => ({
      section,
      entries: Array.from(section.querySelectorAll('tbody tr'), row => ({
        row,
        words: normalize(row.dataset.terms + ' ' + row.querySelector('th').textContent)
      }))
    }))
  }));
  const codes = new Set(groups.map(group => group.code));

  function filter() {
    const tokens = normalize(query.value).split(' ').filter(Boolean);
    const active = Boolean(tokens.length || building.value || floor.value);
    let total = 0;
    let visibleBuildings = 0;
    for (const group of groups) {
      const matchBuilding = !building.value || group.element.dataset.building === building.value;
      let groupCount = 0;
      for (const { section, entries } of group.floors) {
        const matchFloor = !floor.value || section.dataset.floor === floor.value;
        let floorCount = 0;
        for (const { row, words } of entries) {
          row.hidden = !matchBuilding || !matchFloor || !tokens.every(token => {
            const mapped = ({d:'c4',n1:'tx',n2:'kn',n3:'nt'})[token] || token;
            return codes.has(mapped) ? group.code === mapped : words.includes(token);
          });
          if (!row.hidden) floorCount++;
        }
        section.hidden = floorCount === 0;
        groupCount += floorCount;
      }
      group.element.hidden = groupCount === 0;
      group.element.open = active && groupCount > 0;
      group.tally.textContent = groupCount + ' vị trí';
      if (groupCount) visibleBuildings++;
      total += groupCount;
    }
    count.textContent = total + ' vị trí trong ' + visibleBuildings + ' tòa hoặc khu vực';
    empty.hidden = total > 0;
  }

  const params = new URLSearchParams(window.location.search);
  const inputCode = (params.get('toa') || '').toUpperCase();
  building.value = ({D:'C4',N1:'TX',N2:'KN',N3:'NT'})[inputCode] || inputCode;
  floor.value = params.get('tang') || '';
  query.value = params.get('q') || '';
  query.addEventListener('input', filter);
  building.addEventListener('change', filter);
  floor.addEventListener('change', filter);
  reset.addEventListener('click', () => {
    query.value = building.value = floor.value = '';
    filter();
    query.focus();
  });
  document.getElementById('room-filters').hidden = false;
  filter();
}());
