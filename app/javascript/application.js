// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

// Initialize Prism.js for code syntax highlighting
import "prismjs"
import "prismjs/components/prism-markup"
import "prismjs/components/prism-css"
import "prismjs/components/prism-clike"
import "prismjs/components/prism-javascript"
import "prismjs/components/prism-ruby"
import "prismjs/components/prism-python"
import "prismjs/components/prism-bash"
import "prismjs/components/prism-json"
import "prismjs/components/prism-sql"

document.addEventListener("DOMContentLoaded", () => {
  if (typeof Prism !== "undefined") {
    Prism.highlightAll()
  }
})

document.addEventListener("turbo:load", () => {
  if (typeof Prism !== "undefined") {
    Prism.highlightAll()
  }
})
