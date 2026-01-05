import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { entryId: Number }
  static targets = ["starButton", "archiveButton"]

  toggleStar(event) {
    event.preventDefault()
    const form = event.currentTarget.closest("form")
    const button = this.starButtonTarget
    const originalHTML = button.innerHTML
    const originalClasses = button.className

    button.disabled = true
    button.innerHTML = '<svg class="w-5 h-5 animate-spin" fill="none" viewBox="0 0 24 24"><circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle><path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path></svg>'

    fetch(form.action, {
      method: "PATCH",
      headers: {
        "X-CSRF-Token": document.querySelector('meta[name="csrf-token"]').content,
        "Accept": "text/vnd.turbo-stream.html",
        "Content-Type": "application/x-www-form-urlencoded"
      },
      body: new URLSearchParams(new FormData(form))
    })
    .then(response => {
      if (response.ok) {
        return response.text()
      }
      throw new Error("Network response was not ok")
    })
    .then(html => {
      if (html && typeof Turbo !== "undefined") {
        if (Turbo.renderStreamMessage) {
          Turbo.renderStreamMessage(html)
        } else if (Turbo.StreamActions) {
          Turbo.StreamActions.render(html)
        }
      }
    })
    .catch(error => {
      console.error("Error:", error)
      button.innerHTML = originalHTML
      button.className = originalClasses
      alert("Failed to update entry. Please try again.")
    })
    .finally(() => {
      button.disabled = false
    })
  }

  toggleArchive(event) {
    event.preventDefault()
    const form = event.currentTarget.closest("form")
    const button = this.archiveButtonTarget
    const originalHTML = button.innerHTML
    const originalClasses = button.className

    button.disabled = true
    button.innerHTML = '<svg class="w-5 h-5 animate-spin" fill="none" viewBox="0 0 24 24"><circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle><path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path></svg>'

    fetch(form.action, {
      method: "PATCH",
      headers: {
        "X-CSRF-Token": document.querySelector('meta[name="csrf-token"]').content,
        "Accept": "text/vnd.turbo-stream.html",
        "Content-Type": "application/x-www-form-urlencoded"
      },
      body: new URLSearchParams(new FormData(form))
    })
    .then(response => {
      if (response.ok) {
        return response.text()
      }
      throw new Error("Network response was not ok")
    })
    .then(html => {
      if (html && typeof Turbo !== "undefined") {
        if (Turbo.renderStreamMessage) {
          Turbo.renderStreamMessage(html)
        } else if (Turbo.StreamActions) {
          Turbo.StreamActions.render(html)
        }
      }
    })
    .catch(error => {
      console.error("Error:", error)
      button.innerHTML = originalHTML
      button.className = originalClasses
      alert("Failed to update entry. Please try again.")
    })
    .finally(() => {
      button.disabled = false
    })
  }

  delete(event) {
    if (!confirm("Are you sure you want to delete this entry?")) {
      event.preventDefault()
      return
    }

    const form = event.currentTarget.closest("form")
    const card = this.element.closest('[id^="entry_"]')

    fetch(form.action, {
      method: "DELETE",
      headers: {
        "X-CSRF-Token": document.querySelector('meta[name="csrf-token"]').content,
        "Accept": "text/vnd.turbo-stream.html"
      }
    })
    .then(response => {
      if (response.ok) {
        return response.text()
      }
      throw new Error("Network response was not ok")
    })
    .then(html => {
      if (html && typeof Turbo !== "undefined") {
        if (Turbo.renderStreamMessage) {
          Turbo.renderStreamMessage(html)
        } else if (Turbo.StreamActions) {
          Turbo.StreamActions.render(html)
        }
      }
      if (card && !html) {
        card.style.transition = "opacity 0.3s"
        card.style.opacity = "0"
        setTimeout(() => {
          card.remove()
        }, 300)
      }
    })
    .catch(error => {
      console.error("Error:", error)
      alert("Failed to delete entry. Please try again.")
    })
  }
}
