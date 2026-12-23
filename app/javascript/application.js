// app/javascript/application.js
import { createApp } from "vue"
import { initNewsGallery } from "news_gallery"

document.addEventListener("DOMContentLoaded", () => {
  initNewsGallery();

  const navbarApp = document.getElementById("navbar-app");
  if (navbarApp) {
    createApp({
      data() {
        return {
          currentPath: window.location.pathname,
          isMobileMenuOpen: false
        }
      },
      computed: {
        isHomeActive() {
          return this.currentPath === "/"
        },
        isAboutUsActive() {
          return this.currentPath === "/chi-siamo"
        },
        isCoursesActive() {
          return this.currentPath === "/corsi"
        },
        isNewsActive() {
          return this.currentPath === "/notizie"
        },
        isContactsActive() {
          return this.currentPath === "/contatti"
        },
        isBoxersActive() {
          return this.currentPath === "/boxers"
        },
        isAdminSettingsActive() {
          return this.currentPath.startsWith("/admin")
        }
      }
    }).mount(navbarApp)

    const accountMenu = document.getElementById("account-menu");
    if (accountMenu) {
      document.addEventListener("click", (event) => {
        if (accountMenu.open && !accountMenu.contains(event.target)) {
          accountMenu.open = false;
        }
      });
      document.addEventListener("keydown", (event) => {
        if (event.key === "Escape" && accountMenu.open) {
          accountMenu.open = false;
        }
      });
    }
  }
})