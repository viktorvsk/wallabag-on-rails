import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.highlightCode()
  }

  highlightCode() {
    if (typeof Prism !== "undefined") {
      const preElements = this.element.querySelectorAll("pre code")
      preElements.forEach(code => {
        if (!code.classList.contains("language-")) {
          code.classList.add("language-text")
        }
        Prism.highlightElement(code)
      })
    }
  }
}

