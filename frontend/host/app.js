// Flat low-memory presentation for PS5 Nexus WebKit: zero box-shadow,
// zero radial-gradient, minimal DOM with inline X-Globe header & title.
(function () {
  'use strict';
  var output = document.getElementById('console');
  if (!output || document.getElementById('loader')) return;

  function element(tag, id, parent, text) {
    var node = document.createElement(tag);
    if (id) node.id = id;
    if (text) node.textContent = text;
    parent.appendChild(node);
    return node;
  }

  var loader = element('main', 'loader', document.body);
  var topMini = element('div', 'topMini', loader);
  var brandMini = element('div', 'brandMini', topMini);

  var svgNS = 'http://www.w3.org/2000/svg';
  var icon = document.createElementNS(svgNS, 'svg');
  icon.setAttribute('id', 'brandIcon');
  icon.setAttribute('viewBox', '0 0 100 100');
  icon.setAttribute('fill', 'none');
  var polys = [
    ['18,26 26,18 40,32 32,40', '#155DFC'],
    ['18,74 32,60 40,68 26,82', '#155DFC'],
    ['60,32 74,18 82,26 68,40', '#155DFC'],
    ['60,68 68,60 82,74 74,82', '#155DFC']
  ];
  for (var i = 0; i < polys.length; i++) {
    var poly = document.createElementNS(svgNS, 'polygon');
    poly.setAttribute('points', polys[i][0]);
    poly.setAttribute('fill', polys[i][1]);
    icon.appendChild(poly);
  }
  var globe = document.createElementNS(svgNS, 'path');
  globe.setAttribute('fill', '#FFFFFF');
  globe.setAttribute('d', 'M46.13,59.21q-1.83-.78-3.19-2.15t-2.15-3.18-.79-3.89.79-3.88,2.15-3.17,3.19-2.15,3.88-.79,3.88.79,3.17,2.15,2.15,3.17.79,3.88-.79,3.89-2.15,3.19-3.17,2.15-3.88.78T46.13,59.21ZM50,57.95q.65-.9,1.13-1.88.48-.98.77-2.07h-3.8q.3,1.1.77,2.07Q49.34,57.04,50,57.95ZM47.4,57.55q-.45-.82-.79-1.71-.34-.89-.56-1.84h-2.95q.72,1.25,1.81,2.18Q46,57.11,47.4,57.55ZM52.6,57.55q1.4-.45,2.49-1.38,1.09-.93,1.81-2.17h-2.95q-.22.95-.56,1.84Q53.05,56.73,52.6,57.55ZM42.25,52h3.4q-.08-.5-.11-.99-.03-.49-.04-1.01-.01-.52.04-1.01.05-.49.11-.99h-3.4q-.13.5-.19.99-.06.49-.06,1.01,0,.52.06,1.01Q42.12,51.5,42.25,52ZM47.65,52h4.7q.07-.5.11-.99.04-.49.04-1.01,0-.52-.04-1.01-.04-.49-.11-.99h-4.7q-.07.5-.11.99-.04.49-.04,1.01,0,.52.04,1.01Q47.58,51.5,47.65,52ZM54.35,52h3.4q.13-.5.19-.99.06-.49.06-1.01,0-.52-.06-1.01-.06-.49-.19-.99h-3.4q.07.5.11.99.04.49.04,1.01,0,.52-.04,1.01Q54.42,51.5,54.35,52ZM53.95,46h2.95q-.73-1.25-1.81-2.18-1.08-.93-2.49-1.37.45.82.79,1.71Q53.73,45.05,53.95,46ZM48.1,46h3.8q-.3-1.1-.78-2.07-.48-.97-1.12-1.88-.65.9-1.13,1.88Q48.39,44.91,48.1,46ZM43.1,46h2.95q.23-.95.56-1.84.33-.89.79-1.71-1.4.45-2.49,1.37Q43.82,44.74,43.1,46Z');
  icon.appendChild(globe);
  brandMini.appendChild(icon);

  brandMini.appendChild(document.createTextNode('Nexus'));
  element('span', 'brandAccent', brandMini, 'WebKit');
  element('span', 'engineTag', topMini, 'WOBKOT · 3.00–13.60');

  var wrapper = element('div', 'logWrapper', loader);
  wrapper.appendChild(output);
  var progress = element('div', 'progressContainer', loader);
  progress.setAttribute('role', 'progressbar');
  progress.setAttribute('aria-valuemin', '0');
  progress.setAttribute('aria-valuemax', '100');
  var bar = element('div', 'progressBar', progress);
  var label = element('div', 'progressLabel', progress);

  var config = window.WKAL_PAGE || {};
  if (config.version) {
    document.title = 'PS5 Nexus WebKit v' + config.version + ' by Edigax' +
      (config.buildTime ? ' (built ' + config.buildTime + ')' : '');
  }

  var footer = element('div', 'footer', document.body);
  element('div', 'buildInfo', footer, 'PS5 Nexus WebKit' +
    (config.version ? ' v' + config.version : '') +
    ' by Edigax' +
    (config.buildTime ? ' • Built ' + config.buildTime : ''));
  element('div', 'sourceInfo', footer,
    'Credits: Edigax • ufm42 (Wobkot) • itsPLK (Autoloader / Payload Manager / elfldr) • john-tornblom (SDK) • soniciso1 & ntfargo (Relapse)');

  var percent = 0;
  var finished = false;
  var sent = false;

  function update(next, message, state) {
    percent = Math.max(percent, next);
    bar.style.width = percent + '%';
    label.textContent = message;
    progress.setAttribute('aria-valuenow', String(percent));
    progress.setAttribute('aria-valuetext', message);
    progress.setAttribute('data-state', state || 'running');
  }
  update(0, 'Starting WebKit exploit...');

  function readLine(line) {
    var text = line.textContent || '';
    var error = /(?:^|\s)log-(?:error|minus)(?:\s|$)/.test(line.className);
    var summary = /queue finished: \d+\/\d+ completed, (\d+) failed/.exec(text);
    if (summary) {
      finished = true;
      if (Number(summary[1]) !== 0) update(percent, 'Autoload failed. See the log above.', 'error');
      else update(100, sent ? 'PS5 Nexus Ready.' : 'Completed cleanly.', 'done');
      return;
    }
    if (/queue stopped:/.test(text)) {
      finished = true;
      if (error) update(percent, 'Stopped. See the log above.', 'error');
      else if (/ELF loader is already accepting connections|already active on 127\.0\.0\.1:9021/i.test(text)) {
        update(100, 'ELF loader already running. Nothing to do.', 'done');
      } else {
        update(percent, 'Stopped. See the log above.', 'stopped');
      }
      return;
    }
    if (error) {
      update(percent, 'An error occurred. See the log above.', 'error');
      return;
    }
    if (finished) return;
    if (/Autoload: sent \d+ bytes/.test(text)) {
      sent = true;
      update(98, 'Finishing install...');
    } else if (/Staging and sending|Autoload: staging/i.test(text)) {
      update(95, 'Sending PS5 Nexus WebKit installer...');
    } else if (/Wobkot Relapse completed|Created bin thread|kernel exploit complete, we are root/i.test(text)) {
      update(90, 'ELF loader ready...');
    } else if (/Achieved jailbreak|ps9_stage4.*PASS/i.test(text)) {
      update(80, 'Privileges ready...');
    } else if (/Achieved (?:unrestricted kernel RW|kernel ARW)|ps8_stage3.*PASS/i.test(text)) {
      update(65, 'Kernel read/write ready...');
    } else if (/Wobkot Relapse|===RELAPSE===|kernel exploit starting/i.test(text)) {
      update(40, 'Starting kernel exploit...');
    } else if (/Wobkot userland ready|Achieved ROP/i.test(text)) {
      update(30, 'WebKit ready...');
    } else if (/Achieved ARW/i.test(text)) {
      update(20, 'Preparing WebKit...');
    } else if (/Starting Wobkot userland/i.test(text)) {
      update(10, 'Starting WebKit exploit...');
    } else {
      var stage = /\bSTAGE\s*([0-5])\b/i.exec(text);
      if (stage) update(40 + Number(stage[1]) * 10, 'Running kernel exploit...');
    }
  }

  var observer = new MutationObserver(function (records) {
    var changed = [];
    function remember(node) {
      if (node.nodeType !== 1) node = node.parentNode;
      while (node && node.parentNode !== output) node = node.parentNode;
      if (node && changed.indexOf(node) < 0) changed.push(node);
    }
    records.forEach(function (record) {
      if (record.target === output) {
        for (var j = 0; j < record.addedNodes.length; j++) remember(record.addedNodes[j]);
      } else remember(record.target);
    });
    changed.forEach(readLine);
    while (output.children.length > 80) output.removeChild(output.firstElementChild);
    wrapper.scrollTop = wrapper.scrollHeight;
  });
  observer.observe(output, { childList: true, subtree: true, characterData: true, attributes: true, attributeFilter: ['class'] });
}());
