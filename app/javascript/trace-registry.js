// TRACE Verification & Registry Filters
// Uses Turbo events for proper page load handling

document.addEventListener('turbo:load', initTraceRegistry);
document.addEventListener('DOMContentLoaded', initTraceRegistry);

function initTraceRegistry() {
  initTraceVerification();
  initRegistryFilters();
  initSearch();
  initLangToggle();
}

function initTraceVerification() {
  const traceInput = document.getElementById('trace-index');
  const traceSubmit = document.getElementById('trace-submit');
  const traceResult = document.getElementById('trace-result');
  const traceFound = document.getElementById('trace-found');
  const traceNotFound = document.getElementById('trace-not-found');
  const traceError = document.getElementById('trace-error');
  
  // Get index from URL if present
  const urlParams = new URLSearchParams(window.location.search);
  const indexFromUrl = urlParams.get('index');
  if (indexFromUrl && traceInput) {
    traceInput.value = indexFromUrl;
    verifyTrace(indexFromUrl);
  }
  
  if (traceSubmit) {
    traceSubmit.addEventListener('click', function(e) {
      e.preventDefault();
      const index = traceInput ? traceInput.value.trim() : '';
      verifyTrace(index);
    });
  }
  
  if (traceInput) {
    traceInput.addEventListener('keypress', function(e) {
      if (e.key === 'Enter') {
        e.preventDefault();
        const index = traceInput.value.trim();
        verifyTrace(index);
      }
    });
  }
  
  function verifyTrace(index) {
    if (!index || index.length < 6) {
      alert('Index must be at least 6 characters');
      return;
    }
    
    // Show loading state
    if (traceSubmit) {
      traceSubmit.disabled = true;
      traceSubmit.innerHTML = 'VERIFYING...';
    }
    
    // API call
    fetch('/api/trace?index=' + encodeURIComponent(index))
      .then(response => response.json())
      .then(data => {
        if (traceResult) traceResult.style.display = 'block';
        if (traceFound) traceFound.style.display = 'none';
        if (traceNotFound) traceNotFound.style.display = 'none';
        if (traceError) traceError.style.display = 'none';
        
        if (data.status === 'APPROVED') {
          if (traceFound) traceFound.style.display = 'block';
        } else if (data.status === 'NOT_FOUND') {
          if (traceNotFound) traceNotFound.style.display = 'block';
        } else {
          if (traceError) traceError.style.display = 'block';
        }
      })
      .catch(err => {
        console.error('Trace verification error:', err);
        if (traceResult) traceResult.style.display = 'block';
        if (traceFound) traceFound.style.display = 'none';
        if (traceNotFound) traceNotFound.style.display = 'none';
        if (traceError) traceError.style.display = 'block';
      })
      .finally(() => {
        if (traceSubmit) {
          traceSubmit.disabled = false;
          traceSubmit.innerHTML = 'VERIFY <svg width="20" height="20" viewBox="0 0 20 20" fill="none"><path d="M4 10 L16 10 M16 10 L13 7 M16 10 L13 13" stroke="#FFF" stroke-width="1.5"/></svg>';
        }
      });
  }
}

function initRegistryFilters() {
  const filterButtons = document.querySelectorAll('.filter-btn');
  const objectCards = document.querySelectorAll('.registry-object-card');
  
  filterButtons.forEach(button => {
    button.addEventListener('click', function() {
      // Update active state
      filterButtons.forEach(btn => btn.classList.remove('active'));
      this.classList.add('active');
      
      const filter = this.dataset.filter || this.textContent.trim().toLowerCase();
      
      // Filter cards by data-series attribute
      objectCards.forEach(card => {
        const series = card.dataset.series || '';
        const objectIndex = card.querySelector('.object-index')?.textContent || '';
        const objectName = card.querySelector('.object-name')?.textContent || '';
        const objectMaster = card.querySelector('.object-master')?.textContent || '';
        
        let matches = false;
        
        if (filter === 'all') {
          matches = true;
        } else if (series.toUpperCase().includes(filter.toUpperCase())) {
          matches = true;
        } else if (objectIndex.toUpperCase().includes(filter.toUpperCase())) {
          matches = true;
        } else if (objectName.toUpperCase().includes(filter.toUpperCase())) {
          matches = true;
        } else if (objectMaster.toUpperCase().includes(filter.toUpperCase())) {
          matches = true;
        }
        
        card.style.display = matches ? 'block' : 'none';
      });
    });
  });
}

function initSearch() {
  const searchInput = document.querySelector('.search-input');
  const searchButton = document.querySelector('.search-button');
  
  if (searchButton && searchInput) {
    searchButton.addEventListener('click', function() {
      const searchTerm = searchInput.value.trim().toLowerCase();
      const objectCards = document.querySelectorAll('.registry-object-card');
      
      objectCards.forEach(card => {
        const objectIndex = card.querySelector('.object-index')?.textContent || '';
        const objectName = card.querySelector('.object-name')?.textContent || '';
        const objectMaster = card.querySelector('.object-master')?.textContent || '';
        
        if (objectIndex.toLowerCase().includes(searchTerm) ||
            objectName.toLowerCase().includes(searchTerm) ||
            objectMaster.toLowerCase().includes(searchTerm)) {
          card.style.display = 'block';
        } else {
          card.style.display = 'none';
        }
      });
    });
    
    searchInput.addEventListener('keypress', function(e) {
      if (e.key === 'Enter') {
        e.preventDefault();
        searchButton.click();
      }
    });
  }
}

function initLangToggle() {
  const langToggle = document.getElementById('lang-toggle');
  if (langToggle) {
    // Load saved language preference
    const savedLang = localStorage.getItem('preferred_lang') || 'ru';
    updateLangUI(langToggle, savedLang);
    
    langToggle.addEventListener('click', function(e) {
      e.preventDefault();
      const currentLang = langToggle.dataset.lang || 'ru';
      const newLang = currentLang === 'ru' ? 'en' : 'ru';
      
      // Update UI
      updateLangUI(langToggle, newLang);
      
      // Store in localStorage
      localStorage.setItem('preferred_lang', newLang);
      
      // TODO: Implement actual language switching
      // For now, just update the UI
      console.log('Language switched to:', newLang);
    });
  }
}

function updateLangUI(langToggle, lang) {
  langToggle.dataset.lang = lang;
  const langActive = langToggle.querySelector('.lang-active');
  const langInactive = langToggle.querySelector('.lang-inactive');
  if (langActive && langInactive) {
    langActive.textContent = lang.toUpperCase();
    langInactive.textContent = lang === 'ru' ? 'EN' : 'RU';
  }
}
