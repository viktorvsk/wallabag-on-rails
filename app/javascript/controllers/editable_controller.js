import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    url: String,
    paramName: String
  }

  connect() {
    this.originalContent = this.element.textContent.trim()
  }

  save(event) {
    const newContent = this.element.textContent.trim()
    
    // Don't save if content hasn't changed
    if (newContent === this.originalContent) return

    // Don't save empty content if it's required (basic validation)
    if (!newContent) {
      this.element.textContent = this.originalContent
      return
    }

    this.submit(newContent)
  }

  keydown(event) {
    if (event.key === "Enter") {
      event.preventDefault()
      this.element.blur()
    } else if (event.key === "Escape") {
      event.preventDefault()
      this.element.textContent = this.originalContent
      this.element.blur()
    }
  }

  async submit(value) {
    this.element.contentEditable = false
    this.element.classList.add("opacity-50", "cursor-wait")

    try {
      const token = document.querySelector('meta[name="csrf-token"]').content
      const body = new FormData()
      body.append(this.paramNameValue, value)

      const response = await fetch(this.urlValue, {
        method: "PATCH",
        headers: {
          "X-CSRF-Token": token,
          "Accept": "text/vnd.turbo-stream.html, text/html, application/xhtml+xml"
        },
        body: body
      })

      if (response.ok) {
        this.originalContent = value
        this.flashSuccess()
      } else {
        console.error("Failed to save")
        this.element.textContent = this.originalContent
        this.flashError()
      }
    } catch (error) {
      console.error("Error saving:", error)
      this.element.textContent = this.originalContent
      this.flashError()
    } finally {
      this.element.contentEditable = true
      this.element.classList.remove("opacity-50", "cursor-wait")
    }
  }

  flashSuccess() {
    const originalColor = this.element.style.color
    this.element.classList.add("text-green-600")
    setTimeout(() => {
      this.element.classList.remove("text-green-600")
    }, 2000)
  }

  flashError() {
    this.element.classList.add("text-red-600")
    setTimeout(() => {
      this.element.classList.remove("text-red-600")
    }, 2000)
  }
}
