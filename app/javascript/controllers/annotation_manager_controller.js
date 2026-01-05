import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["formPanel", "form", "textInput", "quoteInput", "list"]
  static values = { entryId: Number }

  showForm() {
    this.formPanelTarget.classList.remove("hidden")
    this.textInputTarget.focus()
  }

  hideForm() {
    this.formPanelTarget.classList.add("hidden")
    this.formTarget.reset()
  }

  edit(event) {
    const annotationId = event.currentTarget.dataset.annotationId
    const annotationElement = document.getElementById(`annotation_${annotationId}`)
    if (!annotationElement) return

    const textElement = annotationElement.querySelector(".text-sm.text-gray-700")
    const quoteElement = annotationElement.querySelector(".bg-gray-50 p")

    if (textElement) {
      const currentText = textElement.textContent.trim()
      this.textInputTarget.value = currentText
    }

    if (quoteElement) {
      const currentQuote = quoteElement.textContent.trim().replace(/^"|"$/g, "")
      this.quoteInputTarget.value = currentQuote
    }

    this.showForm()
  }

  connect() {
    this.element.addEventListener("turbo:submit-end", this.handleSubmitEnd.bind(this))
  }

  handleSubmitEnd(event) {
    if (event.detail.success && this.formPanelTarget && !this.formPanelTarget.classList.contains("hidden")) {
      setTimeout(() => {
        this.hideForm()
      }, 100)
    }
  }
}

