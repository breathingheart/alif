// Replace each driveFileId with the file ID from your Google Drive share link.
const PRODUCTS = [
  {
    id: 1,
    name: "Ivory Cotton Straight Kurta",
    category: "Kurtas",
    price: "₹2,499",
    driveFileId: "REPLACE_WITH_DRIVE_FILE_ID_1",
  },
  {
    id: 2,
    name: "Sand Linen Co-ord Set",
    category: "Sets",
    price: "₹3,899",
    driveFileId: "REPLACE_WITH_DRIVE_FILE_ID_2",
  },
  {
    id: 3,
    name: "Midnight Midi Dress",
    category: "Dresses",
    price: "₹3,299",
    driveFileId: "REPLACE_WITH_DRIVE_FILE_ID_3",
  },
];

function getDriveImageUrl(fileId) {
  return `https://lh3.googleusercontent.com/d/${fileId}`;
}

const gridEl = document.getElementById("product-grid");
const filterContainer = document.getElementById("category-filters");

function renderProducts(selectedCategory = "All") {
  const filtered =
    selectedCategory === "All"
      ? PRODUCTS
      : PRODUCTS.filter((item) => item.category === selectedCategory);

  gridEl.innerHTML = filtered
    .map((item) => {
      const imgSrc = getDriveImageUrl(item.driveFileId);
      const subject = encodeURIComponent(`Order Inquiry: ${item.name} (${item.price})`);
      return `
        <article class="product-card">
          <img
            src="${imgSrc}"
            alt="${item.name}"
            loading="lazy"
            onerror="this.alt='Image unavailable — check Drive sharing permission'; this.style.opacity='0.5';"
          />
          <div class="product-info">
            <span class="product-category">${item.category}</span>
            <h4 class="product-title">${item.name}</h4>
            <p class="product-price">${item.price}</p>
            <a class="inquire-link" href="mailto:hello@alifbyalishaaltaf.com?subject=${subject}">
              Inquire to order
            </a>
          </div>
        </article>
      `;
    })
    .join("");
}

filterContainer.addEventListener("click", (event) => {
  const btn = event.target.closest(".filter-btn");
  if (!btn) return;

  document.querySelectorAll(".filter-btn").forEach((b) => b.classList.remove("active"));
  btn.classList.add("active");
  renderProducts(btn.dataset.category);
});

renderProducts();
