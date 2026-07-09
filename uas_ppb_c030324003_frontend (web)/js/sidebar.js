document.addEventListener("DOMContentLoaded", function () {
  const sidebarContainer = document.getElementById("sidebar-container");
  if (!sidebarContainer) return;

  // Mendapatkan nama file saat ini untuk menentukan menu yang aktif secara akurat
  const currentPage =
    window.location.pathname.split("/").pop() || "dashboard.html";

  sidebarContainer.innerHTML = `
        <div class="sidebar">
            <div class="sidebar-brand">
                <div class="brand-icon"><i class="fas fa-id-card"></i></div>
                <div class="brand-text">Sistem Web<br><span>Registrasi</span></div>
            </div>
            <hr class="sidebar-divider">
            <ul class="sidebar-menu">
                <li class="${currentPage === "dashboard.html" ? "active" : ""}">
                    <a href="dashboard.html">
                        <i class="fas fa-th-large"></i> Dashboard Data
                    </a>
                </li>
                <li class="${currentPage === "form_pendaftaran.html" ? "active" : ""}">
                    <a href="form_pendaftaran.html" onclick="localStorage.removeItem('edit_pendaftar');">
                        <i class="fas fa-file-alt"></i> Formulir Baru
                    </a>
                </li>
            </ul>
            <div class="sidebar-footer">
                <hr class="sidebar-divider">
                <a href="login.html" class="logout-btn" onclick="localStorage.clear();">
                    <i class="fas fa-power-off"></i> Keluar Sistem
                </a>
            </div>
        </div>
    `;
});
