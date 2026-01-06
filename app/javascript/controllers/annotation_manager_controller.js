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
    document.addEventListener("selectionchange", this.handleSelection.bind(this))
    this.createTooltip()
  }

  disconnect() {
    document.removeEventListener("selectionchange", this.handleSelection.bind(this))
    if (this.tooltip) this.tooltip.remove()
  }

  createTooltip() {
    this.tooltip = document.createElement("button")
    this.tooltip.className = "fixed hidden z-50 px-3 py-1.5 bg-gray-900 text-white text-sm font-medium rounded shadow-lg transform -translate-x-1/2 -translate-y-full hover:bg-gray-800 transition-colors flex items-center gap-2"
    this.tooltip.innerHTML = `
      <svg class="w-4 h-4" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M11 5H6a2 2 0 00-2 2v11a2 2 0 002 2h11a2 2 0 002-2v-5m-1.414-9.414a2 2 0 112.828 2.828L11.828 15H9v-2.828l8.586-8.586z" /></svg>
      Add Highlight
    `
    this.tooltip.addEventListener("mousedown", (e) => {
      e.preventDefault()
      this.createFromSelection()
    })
    document.body.appendChild(this.tooltip)
  }

  handleSelection() {
    const selection = window.getSelection()

    // Only show if text is selected and it's within the entry content
    // We assume the entry content is wrapped in article element or .prose
    const articleContent = document.querySelector("article")

    if (!selection.toString().trim() || !articleContent || !articleContent.contains(selection.anchorNode)) {
      this.tooltip.classList.add("hidden")
      return
    }

    const range = selection.getRangeAt(0)
    const rect = range.getBoundingClientRect()

    this.tooltip.style.left = `${rect.left + (rect.width / 2)}px`
    this.tooltip.style.top = `${rect.top - 10}px`
    this.tooltip.classList.remove("hidden")
  }

  createFromSelection() {
    const selection = window.getSelection()
    const text = selection.toString().trim()

    if (text) {
      this.showForm()
      this.quoteInputTarget.value = text
      this.textInputTarget.focus()

      // Scroll to form
      this.formPanelTarget.scrollIntoView({ behavior: "smooth", block: "center" })

      this.tooltip.classList.add("hidden")
      selection.removeAllRanges()
    }
  }

  handleSubmitEnd(event) {
    if (event.detail.success && this.formPanelTarget && !this.formPanelTarget.classList.contains("hidden")) {
      setTimeout(() => {
        this.hideForm()
      }, 100)
    }
  }
}

