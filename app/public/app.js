const $ = (id) => document.getElementById(id);

function formatDate(value) {
  if (!value) return "No disponible";
  return new Intl.DateTimeFormat("es-HN", {
    dateStyle: "long",
    timeStyle: "medium",
    timeZone: "America/Tegucigalpa"
  }).format(new Date(value)) + " (Honduras)";
}

function setText(id, value) {
  $(id).textContent = value || "No disponible";
}

async function refreshStatus() {
  try {
    const response = await fetch("/api/status", { cache: "no-store" });
    if (!response.ok) throw new Error("No fue posible consultar el estado");
    const data = await response.json();

    const active = data.nginxActive && data.nodeActive;
    $("deployment-label").textContent = active ? "Despliegue activo" : "Revisar servicios";
    $("platform").textContent = data.platform;
    $("os-name").textContent = data.operatingSystem.split(" ").slice(0, 2).join(" ");
    $("os-version").textContent = data.operatingSystem;
    $("nginx-state").textContent = data.nginxActive ? "Activo" : "No confirmado";
    $("node-state").textContent = data.nodeActive ? "En ejecución" : "Detenido";
    $("server-time").textContent = formatDate(data.timestamp);
    setText("instance-name", data.instanceName);
    setText("instance-id", data.instanceId);
    setText("region", data.region);
    setText("zone", data.zone);
    setText("nginx-version", data.nginxVersion);
    setText("node-version", data.nodeVersion);
    $("refresh-note").textContent = "Información actualizada automáticamente.";
  } catch (error) {
    $("deployment-label").textContent = "Sin conexión con la aplicación";
    $("refresh-note").textContent = "No se pudo actualizar la información. Se volverá a intentar.";
  }
}

refreshStatus();
setInterval(refreshStatus, 30000);
