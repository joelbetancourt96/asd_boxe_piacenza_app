export function initNewsGallery() {
  const lightbox = document.querySelector("[data-news-lightbox]");
  if (!lightbox) return;

  const image = lightbox.querySelector("[data-news-lightbox-image]");
  const title = lightbox.querySelector("[data-news-lightbox-title]");
  const date = lightbox.querySelector("[data-news-lightbox-date]");
  const counter = lightbox.querySelector("[data-news-lightbox-counter]");
  const closeButton = lightbox.querySelector("[data-news-lightbox-close]");
  const prevButton = lightbox.querySelector("[data-news-lightbox-prev]");
  const nextButton = lightbox.querySelector("[data-news-lightbox-next]");
  const counterTemplate = lightbox.dataset.counterTemplate || "{current} / {total}";

  let photos = [];
  let currentIndex = 0;
  let lastTrigger = null;

  const update = () => {
    const photo = photos[currentIndex];
    if (!photo) return;

    image.src = photo.src;
    image.alt = photo.alt;

    const multiple = photos.length > 1;
    counter.textContent = multiple ? counterTemplate.replace("{current}", String(currentIndex + 1)).replace("{total}", String(photos.length)) : "";
    counter.style.display = multiple ? "" : "none";
    prevButton.style.display = multiple ? "inline-flex" : "none";
    nextButton.style.display = multiple ? "inline-flex" : "none";
  };

  const open = (trigger) => {
    const gallery = trigger.closest("[data-news-gallery]");
    if (!gallery) return;

    const triggers = Array.from(gallery.querySelectorAll("[data-news-gallery-image]"));
    photos = triggers.map((item) => ({
      src: item.dataset.fullUrl,
      alt: item.querySelector("img")?.alt || ""
    }));
    currentIndex = Math.max(0, triggers.indexOf(trigger));
    lastTrigger = trigger;

    title.textContent = gallery.dataset.newsGalleryTitle || "";
    date.textContent = gallery.dataset.newsGalleryDate || "";
    update();

    if (typeof lightbox.showModal === "function") {
      lightbox.showModal();
    } else {
      lightbox.setAttribute("open", "");
    }
    document.documentElement.classList.add("overflow-hidden");
    document.body.classList.add("overflow-hidden");
  };

  const close = () => {
    if (lightbox.open) lightbox.close();
  };

  const showOffset = (offset) => {
    if (photos.length < 2) return;
    currentIndex = (currentIndex + offset + photos.length) % photos.length;
    update();
  };

  document.addEventListener("click", (event) => {
    if (!(event.target instanceof Element)) return;

    const trigger = event.target.closest("[data-news-gallery-image]");
    if (!trigger) return;

    event.preventDefault();
    open(trigger);
  });

  closeButton.addEventListener("click", close);
  prevButton.addEventListener("click", () => showOffset(-1));
  nextButton.addEventListener("click", () => showOffset(1));

  lightbox.addEventListener("click", (event) => {
    if (event.target === lightbox || (event.target instanceof Element && event.target.matches("[data-news-lightbox-backdrop]"))) {
      close();
    }
  });

  lightbox.addEventListener("keydown", (event) => {
    if (event.key === "ArrowLeft") {
      event.preventDefault();
      showOffset(-1);
    } else if (event.key === "ArrowRight") {
      event.preventDefault();
      showOffset(1);
    }
  });

  lightbox.addEventListener("close", () => {
    document.documentElement.classList.remove("overflow-hidden");
    document.body.classList.remove("overflow-hidden");
    if (lastTrigger) lastTrigger.focus();
    lastTrigger = null;
  });
}
