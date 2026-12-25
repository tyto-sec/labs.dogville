// Dog Ville — site institucional (versão publicada).
// Pequenos ajustes de interface; a integração real com a loja fica no repositório interno.
document.addEventListener("DOMContentLoaded", function () {
  document.querySelectorAll('a[href^="/"]').forEach(function (link) {
    link.addEventListener("click", function (ev) {
      if (link.getAttribute("href") === "/loja" || link.getAttribute("href") === "/agenda") {
        ev.preventDefault();
        alert("Em breve! Estamos finalizando esta área.");
      }
    });
  });
});
