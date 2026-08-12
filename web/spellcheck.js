// web/spellcheck.js

// Enable spellcheck for all text inputs
function enableSpellCheck() {
  setTimeout(() => {
    // Target all input and textarea elements
    const inputs = document.querySelectorAll('input, textarea');

    inputs.forEach(input => {
      // Only enable for text-like input types
      const type = input.type.toLowerCase();
      const isTextType = [
        'text',
        'email',
        'search',
        'tel',
        'url',
        'password',
        'textarea'
      ].includes(type) || input.tagName.toLowerCase() === 'textarea';

      if (isTextType) {
        input.setAttribute('spellcheck', 'true');
        input.setAttribute('autocorrect', 'on');
        input.setAttribute('autocapitalize', 'sentences');

        // Add CSS to show spell check underline
        input.style.textDecoration = 'underline wavy red';
        input.style.textDecorationSkipInk = 'none';
      }
    });
  }, 500);
}

// Run on page load
if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', enableSpellCheck);
} else {
  enableSpellCheck();
}

// Run periodically to catch Flutter re-renders
setInterval(enableSpellCheck, 2000);

// Also run when Flutter signals it's ready
window.addEventListener('flutter-first-frame', enableSpellCheck);