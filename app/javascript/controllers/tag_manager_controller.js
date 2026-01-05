import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["panel", "form", "input"]
  static values = { entryId: Number }

  connect() {
    if (this.hasFormTarget) {
      this.formTarget.addEventListener("turbo:submit-end", this.handleSubmitEnd.bind(this))
    }
    if (this.hasInputTarget) {
      this.inputTarget.addEventListener("keydown", this.handleKeydown.bind(this))
    }
  }

  toggle(event) {
    event.stopPropagation()
    this.panelTarget.classList.toggle("hidden")
    if (!this.panelTarget.classList.contains("hidden")) {
      this.inputTarget.focus()
      document.addEventListener("click", this.handleOutsideClick.bind(this))
    }
  }

  close() {
    this.panelTarget.classList.add("hidden")
    document.removeEventListener("click", this.handleOutsideClick.bind(this))
  }

  quickAdd(event) {
    const tag = event.currentTarget.dataset.tag
    const currentValue = this.inputTarget.value
    const tags = currentValue.split(",").map(t => t.trim()).filter(t => t.length > 0)
    
    if (!tags.includes(tag)) {
      tags.push(tag)
      this.inputTarget.value = tags.join(", ")
    }
  }

  handleKeydown(event) {
    if (event.key === "Enter" && !event.shiftKey && !event.ctrlKey && !event.metaKey) {
      event.preventDefault()
      if (this.hasFormTarget && this.inputTarget.value.trim().length > 0) {
        this.formTarget.requestSubmit()
      }
    }
  }

  handleOutsideClick(event) {
    if (!this.element.contains(event.target)) {
      this.close()
    }
  }

  handleSubmitEnd(event) {
    if (event.detail.success && this.panelTarget && !this.panelTarget.classList.contains("hidden")) {
      setTimeout(() => {
        this.close()
        if (this.hasInputTarget) {
          this.inputTarget.value = ""
        }
      }, 100)
    }
  }

  disconnect() {
    document.removeEventListener("click", this.handleOutsideClick.bind(this))
    if (this.hasFormTarget) {
      this.formTarget.removeEventListener("turbo:submit-end", this.handleSubmitEnd.bind(this))
    }
    if (this.hasInputTarget) {
      this.inputTarget.removeEventListener("keydown", this.handleKeydown.bind(this))
    }
  }
}
