// Sidebar behavior: mobile drawer toggle and entry filtering. All data is in
// the DOM (data-search / data-type / data-env attributes); nothing is fetched.
(() => {
  const SIDEBAR_DEFAULT_WIDTH = 285;
  const SIDEBAR_MIN_WIDTH = 220;
  const SIDEBAR_MAX_WIDTH = 520;
  const SIDEBAR_WIDTH_STORAGE_KEY = 'lax-sidebar-width';
  let searchHasSelectedRead = false;
  let selectedTag = '';
  // The standalone library's page, 1-based; the landing page always shows
  // its first page and links to the standalone library for the rest.
  let submissionPage = 1;
  let syncTagFromUrl = () => {};

  function isMobile() {
    return window.matchMedia('(max-width: 900px)').matches;
  }

  function words(value) {
    const normalized = value.normalize('NFKD').replace(/\p{M}/gu, '').toLocaleLowerCase();
    return normalized.match(/[\p{L}\p{N}]+/gu) || [];
  }

  function containsWord(haystack, needle) {
    return haystack.some((word) => word.includes(needle));
  }

  function stateRank(state) {
    if (state === 'registered') return 0;
    if (state === 'draft') return 1;
    return 2;
  }

  function filterList(list, search, type, emptyId, tag = '', environment = '') {
    const query = words(search);
    const rows = [...list.querySelectorAll('li[data-search], li[data-search-title]')];
    const titleHits = new Map();
    let visible = 0;
    rows.forEach((li) => {
      let hidden = false;
      if (li.dataset.searchTitle !== undefined) {
        const title = words(li.dataset.searchTitle);
        const concepts = words(li.dataset.searchConcepts || '');
        titleHits.set(li, query.filter((word) => containsWord(title, word)).length);
        if (query.some((word) => !containsWord(title, word) && !containsWord(concepts, word))) hidden = true;
      } else if (search) {
        const haystack = words(li.dataset.search ?? '');
        if (query.some((word) => !containsWord(haystack, word))) hidden = true;
      }
      if (!hidden && type !== 'all' && li.dataset.type !== type) hidden = true;
      if (!hidden && tag && li.dataset.tags !== undefined && !li.dataset.tags.includes(`|${tag}|`)) hidden = true;
      if (!hidden && environment && li.dataset.env !== environment) hidden = true;
      li.hidden = hidden;
      if (!hidden) visible += 1;
    });

    // The index rows carry two separate search fields. Keep registered work
    // before drafts, then prefer rows with more query words in their title.
    // Each row stays below its group heading while filtering.
    if (rows.some((row) => row.dataset.searchTitle !== undefined)) {
      rows.sort((a, b) => stateRank(a.dataset.state) - stateRank(b.dataset.state)
        || (titleHits.get(b) || 0) - (titleHits.get(a) || 0)
        || Number(a.dataset.searchOrder) - Number(b.dataset.searchOrder));
      const empty = document.getElementById(emptyId);
      const draftHeading = list.querySelector('[data-entry-group="draft"]');
      if (draftHeading) {
        const boundary = (row) => {
          if (row.dataset.state === 'draft') return empty;
          return draftHeading;
        };
        rows.forEach((row) => list.insertBefore(row, boundary(row)));
      } else {
        rows.forEach((row) => list.insertBefore(row, empty));
      }
    }

    const empty = document.getElementById(emptyId);
    if (empty) empty.hidden = visible > 0;
    return visible;
  }

  function submissionSearchInput() {
    return document.getElementById('filter-search') || document.getElementById('submissions-search');
  }

  // Only the standalone library pages; the landing page shows a preview.
  function pagedLibrary() {
    return Boolean(document.getElementById('submissions-pagination'));
  }

  function urlPage() {
    const value = Number.parseInt(new URLSearchParams(window.location.search).get('page') ?? '', 10);
    return Number.isFinite(value) && value > 1 ? value : 1;
  }

  // The standalone library's address for a page of the current search and
  // topic: `?page=N`, with page 1 carrying no parameter.
  function libraryUrl(page) {
    const url = new URL(window.location.href);
    const search = submissionSearchInput()?.value.trim() ?? '';
    if (search) url.searchParams.set('q', search);
    else url.searchParams.delete('q');
    if (page > 1) url.searchParams.set('page', String(page));
    else url.searchParams.delete('page');
    return url;
  }

  function syncLibraryUrl(push) {
    if (!pagedLibrary()) return;
    const url = libraryUrl(submissionPage);
    const next = `${url.pathname}${url.search}${url.hash}`;
    if (next === `${window.location.pathname}${window.location.search}${window.location.hash}`) return;
    if (push) window.history.pushState(null, '', next);
    else window.history.replaceState(null, '', next);
  }

  function updateTagStatus(total, start, end) {
    const status = document.getElementById('tag-results-status');
    if (!status) return;
    const active = document.querySelector(`[data-tag-filter="${CSS.escape(selectedTag)}"]`);
    const label = active?.querySelector('span')?.textContent ?? selectedTag;
    const search = submissionSearchInput()?.value.trim();
    const suffix = search ? ' matching your search' : '';
    const shown = end - start;
    const count = total === shown ? `${total}` : start > 0 || pagedLibrary() ? `${start + 1}–${end} of ${total}` : `${shown} of ${total}`;
    status.textContent = selectedTag
      ? `Showing ${count} ${total === 1 ? 'submission' : 'submissions'} tagged “${label}”${suffix}.`
      : `Showing ${count} ${total === 1 ? 'submission' : 'submissions'}${suffix}.`;
  }

  function updateTagCounts(list, search) {
    const query = words(search);
    const rows = [...list.querySelectorAll('li[data-search-title]')].filter((row) => {
      const title = words(row.dataset.searchTitle);
      const concepts = words(row.dataset.searchConcepts || '');
      return !query.some((word) => !containsWord(title, word) && !containsWord(concepts, word));
    });
    document.querySelectorAll('[data-tag-filter]').forEach((button) => {
      const tag = button.dataset.tagFilter;
      const count = rows.filter((row) => !tag || row.dataset.tags?.includes(`|${tag}|`)).length;
      const label = button.querySelector('span')?.textContent ?? tag;
      const badge = button.querySelector('b');
      if (badge) badge.textContent = String(count);
      button.setAttribute('aria-label', `${label}, ${count} ${count === 1 ? 'submission' : 'submissions'}`);
    });
  }

  // Rows past the current page stay findable with the browser's Find
  // (hidden="until-found"); rows the search or topic excludes do not.
  function applySubmissionPagination(list, total) {
    const size = Number(list.dataset.pageSize) || Math.max(total, 1);
    const pages = Math.max(1, Math.ceil(total / size));
    submissionPage = pagedLibrary() ? Math.min(Math.max(submissionPage, 1), pages) : 1;
    const start = Math.min((submissionPage - 1) * size, total);
    const end = Math.min(start + size, total);
    const rows = [...list.querySelectorAll('li[data-search-title]')].filter((row) => !row.hidden);
    rows.forEach((row, index) => {
      if (index < start || index >= end) row.setAttribute('hidden', 'until-found');
    });
    renderPager(total, start, end, pages);
    updateAllLink(total, end);
    return { start, end };
  }

  // Previous, the first and last page, the current page with its
  // neighbours, and an ellipsis for each longer run left out.
  function pageWindow(page, pages) {
    if (pages <= 7) return Array.from({ length: pages }, (_, index) => index + 1);
    const shown = new Set([1, pages, page - 1, page, page + 1]);
    if (page <= 4) [2, 3, 4, 5].forEach((value) => shown.add(value));
    if (page >= pages - 3) [pages - 4, pages - 3, pages - 2, pages - 1].forEach((value) => shown.add(value));
    const sorted = [...shown].filter((value) => value >= 1 && value <= pages).sort((a, b) => a - b);
    const items = [];
    sorted.forEach((value, index) => {
      const previous = sorted[index - 1];
      if (previous !== undefined && value - previous === 2) items.push(previous + 1);
      else if (previous !== undefined && value - previous > 2) items.push(null);
      items.push(value);
    });
    return items;
  }

  function renderPager(total, start, end, pages) {
    const pager = document.getElementById('submissions-pager');
    const nav = document.getElementById('submissions-pagination');
    if (!pager || !nav) return;
    pager.hidden = pages <= 1;
    const range = document.getElementById('submissions-pager-range');
    if (range) range.textContent = total ? `Showing ${start + 1}–${end} of ${total}` : '';
    if (pages <= 1) {
      nav.replaceChildren();
      return;
    }

    const list = document.createElement('ul');
    list.className = 'pagination-list';
    const add = (node, className = '') => {
      const item = document.createElement('li');
      if (className) item.className = className;
      item.append(node);
      list.append(item);
    };
    const pageLink = (page) => {
      const link = document.createElement('a');
      link.className = 'pagination-link';
      const url = libraryUrl(page);
      link.href = `${url.pathname}${url.search}`;
      link.dataset.page = String(page);
      return link;
    };
    // Previous/Next keep their place at the ends; an end with no page
    // behind it is plain text, not a link, so it is never focusable.
    const step = (page, label, rel) => {
      const arrow = document.createElement('span');
      arrow.setAttribute('aria-hidden', 'true');
      arrow.textContent = rel === 'prev' ? '‹' : '›';
      let node;
      if (page) {
        node = pageLink(page);
        node.rel = rel;
      } else {
        node = document.createElement('span');
        node.className = 'pagination-link';
        node.setAttribute('aria-disabled', 'true');
      }
      node.classList.add(`pagination-${rel}`);
      if (rel === 'prev') node.append(arrow, ` ${label}`);
      else node.append(`${label} `, arrow);
      add(node, 'pagination-step');
    };

    step(submissionPage > 1 ? submissionPage - 1 : 0, 'Previous', 'prev');
    pageWindow(submissionPage, pages).forEach((page) => {
      if (page === null) {
        const gap = document.createElement('span');
        gap.className = 'pagination-gap';
        gap.textContent = '…';
        add(gap);
        return;
      }
      const link = pageLink(page);
      link.textContent = String(page);
      link.setAttribute('aria-label', `Page ${page}`);
      if (page === submissionPage) link.setAttribute('aria-current', 'page');
      add(link);
    });
    step(submissionPage < pages ? submissionPage + 1 : 0, 'Next', 'next');
    nav.replaceChildren(list);
  }

  // The landing page's way into the standalone library: all of it, or,
  // while a search or topic leaves more rows than the preview shows, the
  // same filtered result there.
  function updateAllLink(total, shown) {
    const link = document.getElementById('submissions-all-link');
    if (!link) return;
    if (link.dataset.base === undefined) link.dataset.base = link.getAttribute('href');
    const base = link.dataset.base;
    const search = submissionSearchInput()?.value.trim() ?? '';
    const noun = (count) => (count === 1 ? 'submission' : 'submissions');
    let href = base;
    let label;
    if ((search || selectedTag) && total > shown) {
      const params = new URLSearchParams();
      if (search) params.set('q', search);
      if (selectedTag) params.set('tag', selectedTag);
      href = `${base}?${params}`;
      label = `All ${total} matching ${noun(total)}`;
    } else {
      const all = Number(link.dataset.total) || total;
      label = `All ${all} ${noun(all)}`;
    }
    link.setAttribute('href', href);
    if (link.firstChild && link.firstChild.nodeType === 3) link.firstChild.textContent = `${label} `;
  }

  function applySidebarFilters() {
    const list = document.getElementById('entry-list');
    if (!list) return;
    const searchEl = document.getElementById('filter-search');
    const typeEl = document.getElementById('filter-type');
    const environmentEl = document.getElementById('filter-environment');
    const search = searchEl ? searchEl.value.trim().toLowerCase() : '';
    const type = typeEl ? typeEl.value : 'all';
    const environment = environmentEl ? environmentEl.value : '';
    filterList(list, search, type, 'entry-list-empty', '', environment);
    const openProblems = document.getElementById('open-problems-list');
    if (openProblems) {
      filterList(openProblems, search, type, 'open-problems-list-empty');
    }

    // A group heading shows only while its group has a visible row.
    list.querySelectorAll('li.entry-heading').forEach((heading) => {
      let any = false;
      for (let el = heading.nextElementSibling; el && !el.classList.contains('entry-heading'); el = el.nextElementSibling) {
        if ((el.dataset.search !== undefined || el.dataset.searchTitle !== undefined) && !el.hidden) {
          any = true;
          break;
        }
      }
      heading.hidden = !any;
    });
  }

  function applySubmissionFilters() {
    const submissions = document.getElementById('submissions-list');
    if (!submissions) return;
    const searchEl = submissionSearchInput();
    const search = searchEl?.value.trim().toLowerCase() ?? '';
    const randomSubmission = document.querySelector('.random-submission');
    if (randomSubmission) randomSubmission.hidden = Boolean(searchEl?.value.length);
    updateTagCounts(submissions, search);
    const total = filterList(submissions, search, 'all', 'submissions-list-empty', selectedTag);
    const { start, end } = applySubmissionPagination(submissions, total);
    updateTagStatus(total, start, end);
    // Normalise the address: drop an out-of-range or redundant page, and
    // keep the standalone search in it so a result can be shared.
    syncLibraryUrl(false);
    // Search results live in the always-visible Read section. Move there
    // once when a visitor begins a new search, not on every keystroke.
    const readAction = document.querySelector('[data-landing-action="read"]');
    if (search && !searchHasSelectedRead) {
      readAction?.click();
      searchHasSelectedRead = true;
    } else if (!search) {
      searchHasSelectedRead = false;
    }
  }

  function applyFilters() {
    applySidebarFilters();
    applySubmissionFilters();
  }

  function setupFilters() {
    const search = document.getElementById('filter-search');
    const submissionsSearch = document.getElementById('submissions-search');
    const type = document.getElementById('filter-type');
    const environment = document.getElementById('filter-environment');
    function connectSearch(source, mirror) {
      if (!source) return;
      source.addEventListener('input', () => {
        if (mirror) mirror.value = source.value;
        submissionPage = 1;
        applyFilters();
      });
    }
    connectSearch(search, submissionsSearch);
    connectSearch(submissionsSearch, search);
    if (type) type.addEventListener('change', applyFilters);
    if (environment) environment.addEventListener('change', applyFilters);
  }

  function setupRandomSubmission() {
    const link = document.querySelector('[data-random-submission-link]');
    const candidates = [...document.querySelectorAll('[data-random-submission-candidate]')];
    if (!link || !candidates.length) return;
    const selected = candidates[Math.floor(Math.random() * candidates.length)];
    link.href = selected.href;
    link.replaceChildren(...[...selected.childNodes].map((node) => node.cloneNode(true)));
  }

  function setupSubmissionPages() {
    const list = document.getElementById('submissions-list');
    const nav = document.getElementById('submissions-pagination');
    if (!list || !nav) return;
    submissionPage = urlPage();
    const search = document.getElementById('submissions-search');
    const query = new URLSearchParams(window.location.search).get('q');
    if (search && query) search.value = query;

    nav.addEventListener('click', (event) => {
      const link = event.target.closest?.('a[data-page]');
      if (!link || event.button !== 0 || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
      event.preventDefault();
      submissionPage = Number(link.dataset.page);
      syncLibraryUrl(true);
      applySubmissionFilters();
      // Start the new page at its first row, for the eye and for the
      // keyboard: the next Tab reaches the first submission.
      list.scrollIntoView({ block: 'start' });
      list.focus({ preventScroll: true });
    });

    // Browser Find may reveal a row of another page; show that page.
    list.querySelectorAll('li[data-search-title]').forEach((row) => {
      row.addEventListener('beforematch', () => {
        const candidates = [...list.querySelectorAll('li[data-search-title]')]
          .filter((candidate) => !candidate.hasAttribute('hidden') || candidate.getAttribute('hidden') === 'until-found');
        const index = candidates.indexOf(row);
        const size = Number(list.dataset.pageSize);
        if (index < 0 || !size) return;
        submissionPage = Math.floor(index / size) + 1;
        syncLibraryUrl(true);
        applySubmissionFilters();
      });
    });
  }

  function setupLibraryHistory() {
    if (!document.getElementById('submissions-list')) return;
    window.addEventListener('popstate', () => {
      syncTagFromUrl();
      if (pagedLibrary()) {
        submissionPage = urlPage();
        const search = document.getElementById('submissions-search');
        if (search) search.value = new URLSearchParams(window.location.search).get('q') ?? '';
      }
      applyFilters();
    });
  }

  // Submission ids stay out of the visible library titles, but find-in-page
  // can reveal a hidden="until-found" alias. Turn that reveal into a
  // short-lived mark on the title the visitor actually wants to see.
  function setupNativeSubmissionFind() {
    const markers = [...document.querySelectorAll('[data-submission-find-alias]')];
    if (!markers.length) return;
    let resetTimer;

    markers.forEach((marker) => {
      marker.addEventListener('beforematch', () => {
        const row = marker.closest('.submissions-list-item');
        if (!row) return;
        clearTimeout(resetTimer);
        document.querySelectorAll('.submissions-list-item.native-find-match')
          .forEach((previous) => previous.classList.remove('native-find-match'));
        row.classList.add('native-find-match');
        row.scrollIntoView({ block: 'center' });
        resetTimer = setTimeout(() => row.classList.remove('native-find-match'), 8000);

        // The browser removes hidden after beforematch. Restore it on the
        // next task so the same id can be found again without reloading.
        setTimeout(() => marker.setAttribute('hidden', 'until-found'), 0);
      });
    });
  }

  function setupTagFilters() {
    const buttons = [...document.querySelectorAll('[data-tag-filter]')];
    if (!buttons.length) return;
    const list = document.querySelector('.tag-chip-list');
    const keys = new Set(buttons.map((button) => button.dataset.tagFilter));

    function fitTagRows() {
      if (!list) return;
      buttons.forEach((button) => { button.hidden = false; });
      const tops = buttons.map((button) => button.offsetTop);
      const rows = [...new Set(tops)].sort((a, b) => a - b);
      const lastVisibleTop = rows[2] ?? Number.POSITIVE_INFINITY;
      buttons.forEach((button, index) => { button.hidden = tops[index] > lastVisibleTop; });
    }

    let resizeFrame;
    function queueTagFit() {
      cancelAnimationFrame(resizeFrame);
      resizeFrame = requestAnimationFrame(fitTagRows);
    }

    function urlTag() {
      const tag = new URLSearchParams(window.location.search).get('tag') ?? '';
      return keys.has(tag) ? tag : '';
    }

    function updateUrl(tag) {
      const url = new URL(window.location.href);
      if (tag) url.searchParams.set('tag', tag);
      else url.searchParams.delete('tag');
      if (document.getElementById('landing-panel-read')) url.searchParams.set('view', 'read');
      else url.searchParams.delete('view');
      url.searchParams.delete('page');
      window.history.pushState(null, '', `${url.pathname}${url.search}${url.hash}`);
    }

    function selectTag(tag, updateHistory) {
      selectedTag = keys.has(tag) ? tag : '';
      buttons.forEach((button) => {
        button.setAttribute('aria-pressed', button.dataset.tagFilter === selectedTag ? 'true' : 'false');
      });
      submissionPage = 1;
      if (updateHistory) updateUrl(selectedTag);
      applySubmissionFilters();
    }

    buttons.forEach((button) => {
      button.addEventListener('click', () => {
        const tag = button.dataset.tagFilter;
        selectTag(tag === selectedTag ? '' : tag, true);
      });
    });
    syncTagFromUrl = () => {
      selectedTag = urlTag();
      buttons.forEach((button) => {
        button.setAttribute('aria-pressed', button.dataset.tagFilter === selectedTag ? 'true' : 'false');
      });
    };
    syncTagFromUrl();
    fitTagRows();
    window.addEventListener('resize', queueTagFit);
    document.fonts?.ready.then(queueTagFit);
  }

  function setupEntryTooltips() {
    const links = [...document.querySelectorAll('#entry-list .entry-link[data-full-title]')];
    if (!links.length) return;
    const tooltip = document.createElement('div');
    tooltip.id = 'sidebar-entry-tooltip';
    tooltip.className = 'sidebar-entry-tooltip';
    tooltip.setAttribute('role', 'tooltip');
    tooltip.hidden = true;
    document.body.append(tooltip);
    let activeLink;

    function hide() {
      if (activeLink) activeLink.removeAttribute('aria-describedby');
      activeLink = undefined;
      tooltip.hidden = true;
    }

    function show(link) {
      if (isMobile()) return;
      const label = link.querySelector('.entry-label-text');
      if (!label || label.scrollWidth <= label.clientWidth + 1) {
        hide();
        return;
      }
      if (activeLink && activeLink !== link) activeLink.removeAttribute('aria-describedby');
      activeLink = link;
      tooltip.textContent = link.dataset.fullTitle;
      tooltip.hidden = false;
      link.setAttribute('aria-describedby', tooltip.id);
      const anchor = link.getBoundingClientRect();
      const top = Math.min(
        Math.max(anchor.top + anchor.height / 2 - tooltip.offsetHeight / 2, 8),
        window.innerHeight - tooltip.offsetHeight - 8,
      );
      tooltip.style.left = `${anchor.right + 9}px`;
      tooltip.style.top = `${top}px`;
    }

    links.forEach((link) => {
      link.addEventListener('mouseenter', () => show(link));
      link.addEventListener('mouseleave', hide);
      link.addEventListener('focus', () => show(link));
      link.addEventListener('blur', hide);
    });
    const sidebar = document.getElementById('sidebar');
    if (sidebar) sidebar.addEventListener('scroll', hide, { passive: true });
    window.addEventListener('resize', hide);
  }

  function setupSidebarResize() {
    const sidebar = document.getElementById('sidebar');
    const resizer = document.getElementById('sidebar-resizer');
    if (!sidebar || !resizer || !document.documentElement?.style) return;

    function storedWidth() {
      try {
        const value = Number.parseFloat(localStorage.getItem(SIDEBAR_WIDTH_STORAGE_KEY) || '');
        return Number.isFinite(value) ? value : undefined;
      } catch {
        return undefined;
      }
    }

    function saveWidth(value) {
      try {
        localStorage.setItem(SIDEBAR_WIDTH_STORAGE_KEY, String(Math.round(value)));
      } catch {
        // Resizing still works when storage is unavailable or disabled.
      }
    }

    function clampWidth(value) {
      return Math.min(SIDEBAR_MAX_WIDTH, Math.max(SIDEBAR_MIN_WIDTH, value));
    }

    let width = clampWidth(storedWidth() ?? SIDEBAR_DEFAULT_WIDTH);
    let dragStartX = 0;
    let dragStartWidth = width;
    let dragging = false;

    function applyWidth(value) {
      width = clampWidth(value);
      document.documentElement.style.setProperty('--sidebar-width', `${Math.round(width)}px`);
      resizer.setAttribute('aria-valuenow', String(Math.round(width)));
    }

    function notifyLayoutChange() {
      window.dispatchEvent(new Event('resize'));
    }

    function finishResize(event) {
      if (!dragging) return;
      dragging = false;
      document.body.classList.remove('sidebar-resizing');
      saveWidth(width);
      if (event?.pointerId !== undefined && resizer.hasPointerCapture?.(event.pointerId))
        resizer.releasePointerCapture(event.pointerId);
      notifyLayoutChange();
    }

    applyWidth(width);

    resizer.addEventListener('pointerdown', (event) => {
      if (isMobile() || event.button !== 0) return;
      event.preventDefault();
      dragging = true;
      dragStartX = event.clientX;
      dragStartWidth = width;
      document.body.classList.add('sidebar-resizing');
      resizer.setPointerCapture?.(event.pointerId);
    });
    resizer.addEventListener('pointermove', (event) => {
      if (!dragging) return;
      applyWidth(dragStartWidth + event.clientX - dragStartX);
    });
    resizer.addEventListener('pointerup', finishResize);
    resizer.addEventListener('pointercancel', finishResize);
    resizer.addEventListener('lostpointercapture', finishResize);
    window.addEventListener('blur', finishResize);
    resizer.addEventListener('keydown', (event) => {
      let nextWidth;
      const step = event.shiftKey ? 32 : 10;
      if (event.key === 'ArrowLeft') nextWidth = width - step;
      if (event.key === 'ArrowRight') nextWidth = width + step;
      if (event.key === 'Home') nextWidth = SIDEBAR_MIN_WIDTH;
      if (event.key === 'End') nextWidth = SIDEBAR_MAX_WIDTH;
      if (nextWidth === undefined) return;
      event.preventDefault();
      applyWidth(nextWidth);
      saveWidth(width);
      notifyLayoutChange();
    });
  }

  function setupToggle() {
    const sidebar = document.getElementById('sidebar');
    const backdrop = document.getElementById('sidebar-backdrop');
    const shell = document.getElementById('content-shell');
    const header = document.querySelector('.site-header');
    const toggleBtn = document.getElementById('sidebar-toggle');
    if (!sidebar || !toggleBtn) return;

    function visible() {
      if (isMobile()) return sidebar.classList.contains('open');
      return !shell || !shell.classList.contains('sidebar-hidden');
    }
    function setVisible(v) {
      if (isMobile()) {
        sidebar.classList.toggle('open', v);
        if (backdrop) backdrop.classList.toggle('open', v);
      } else if (shell) {
        shell.classList.toggle('sidebar-hidden', !v);
        if (header) header.classList.toggle('sidebar-hidden', !v);
      }
      toggleBtn.setAttribute('aria-expanded', v ? 'true' : 'false');
    }
    toggleBtn.addEventListener('click', () => setVisible(!visible()));
    if (backdrop) backdrop.addEventListener('click', () => setVisible(false));
    document.addEventListener('keydown', (event) => {
      if (event.key === 'Escape' && isMobile() && visible()) setVisible(false);
    });
    if (isMobile()) {
      toggleBtn.setAttribute('aria-expanded', 'false');
      requestAnimationFrame(() => requestAnimationFrame(() => {
        sidebar.classList.add('ready');
        if (backdrop) backdrop.classList.add('ready');
      }));
    } else {
      // A page may ship with the sidebar already collapsed (the paper page).
      toggleBtn.setAttribute('aria-expanded', visible() ? 'true' : 'false');
    }
  }

  function init() {
    setupRandomSubmission();
    setupSubmissionPages();
    setupFilters();
    setupTagFilters();
    setupLibraryHistory();
    setupNativeSubmissionFind();
    applyFilters();
    setupEntryTooltips();
    setupSidebarResize();
    setupToggle();
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
})();
