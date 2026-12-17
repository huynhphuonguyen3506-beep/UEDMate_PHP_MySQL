(function () {
  'use strict';
  const aliases={'C4':'D','TDTT':'C2'};
  for (const group of document.querySelectorAll('details.room-building')) {
    const code=group.dataset.building, target=aliases[code]||code;
    for (const row of group.querySelectorAll('tbody tr[id]')) {
      const header=row.querySelector('th');
      if (!header) continue;
      const link=document.createElement('a');
      link.href='chi-duong.html?toa='+encodeURIComponent(target)+'&phong='+encodeURIComponent(row.id);
      link.textContent='Xem tuyến thử đến tòa'; link.className='room-route-link';
      header.appendChild(document.createElement('br')); header.appendChild(link);
    }
  }
}());
