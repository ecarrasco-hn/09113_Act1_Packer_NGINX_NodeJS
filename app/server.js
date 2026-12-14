// Servidor Node.js para la Actividad 1 - UNIR Herramientas DevOps
// No requiere dependencias externas. Escucha en el puerto 3000.
"use strict";

const http = require("http");
const fs = require("fs");
const path = require("path");
const os = require("os");
const { execFile } = require("child_process");

const PORT = Number(process.env.PORT || 3000);
const PUBLIC_DIR = path.join(__dirname, "public");


function run(command, args = [], timeout = 2500) {
  return new Promise((resolve) => {
    execFile(command, args, { timeout, windowsHide: true }, (error, stdout, stderr) => {
      const output = `${stdout || ""}${stderr || ""}`.trim();
      resolve(error && !output ? "" : output);
    });
  });
}


function readOsRelease() {
  try {
    const raw = fs.readFileSync("/etc/os-release", "utf8");
    const values = Object.fromEntries(
      raw.split(/\r?\n/).filter(Boolean).map((line) => {
        const i = line.indexOf("=");
        return i > 0 ? [line.slice(0, i), line.slice(i + 1).replace(/^"|"$/g, "")] : null;
      }).filter(Boolean)
    );
    return values.PRETTY_NAME || values.NAME || os.type();
  } catch {
    return `${os.type()} ${os.release()}`;
  }
}

async function getAwsMetadata() {
  // IMDSv2: solicita token y luego consulta metadatos sin utilizar credenciales.
  try {
    const tokenResponse = await fetch(
      "http://169.254.169.254/latest/api/token",
      {
        method: "PUT",
        headers: { "X-aws-ec2-metadata-token-ttl-seconds": "60" },
        signal: AbortSignal.timeout(1200)
      }
    );
    if (!tokenResponse.ok) return null;
    const token = await tokenResponse.text();

    async function metadata(item) {
      const response = await fetch(`http://169.254.169.254/latest/meta-data/${item}`, {
        headers: { "X-aws-ec2-metadata-token": token },
        signal: AbortSignal.timeout(1200)
      });
      return response.ok ? (await response.text()).trim() : "";
    }

    const [instanceId, availabilityZone] = await Promise.all([
      metadata("instance-id"),
      metadata("placement/availability-zone")
    ]);

    return instanceId ? {
      instanceId,
      region: availabilityZone ? availabilityZone.replace(/[a-z]$/, "") : ""
    } : null;
  } catch {
    return null;
  }
}


async function getGcpMetadata() {
  // Google Compute Engine: consulta el servidor de metadatos.
  const baseUrl = "http://metadata.google.internal/computeMetadata/v1/instance";

  async function metadata(item) {
    try {
      const response = await fetch(`${baseUrl}/${item}`, {
        headers: { "Metadata-Flavor": "Google" },
        signal: AbortSignal.timeout(1200)
      });

      return response.ok ? (await response.text()).trim() : "";
    } catch {
      return "";
    }
  }

  try {
    const [instanceId, instanceName, zonePath] = await Promise.all([
      metadata("id"),
      metadata("name"),
      metadata("zone")
    ]);

    if (!instanceId) return null;

    // La zona llega como:
    // projects/123456789/zones/us-central1-a
    const zone = zonePath.split("/").pop() || "";
    const region = zone.replace(/-[a-z]$/, "");

    return {
      instanceId,
      instanceName,
      zone,
      region
    };
  } catch {
    return null;
  }
}


async function getStatus() {
  const [nginxVersion, nginxService, gcp, aws] = await Promise.all([
    run("nginx", ["-v"]),
    run("systemctl", ["is-active", "nginx"]),
    getGcpMetadata(),
    getAwsMetadata()
  ]);

  const cloud = gcp
    ? {
      platform: "Google Cloud Platform",
      instanceId: gcp.instanceId,
      instanceName: gcp.instanceName,
      region: gcp.region,
      zone: gcp.zone
    }
    : aws
      ? {
        platform: "AWS EC2",
        instanceId: aws.instanceId,
        instanceName: "No disponible",
        region: aws.region,
        zone: "No disponible"
      }
      : {
        platform: "No detectada",
        instanceId: "No disponible",
        instanceName: "No disponible",
        region: "No disponible",
        zone: "No disponible"
      };

  const versionMatch = nginxVersion.match(/nginx\/([^\s]+)/i);

  return {
    timestamp: new Date().toISOString(),
    student: "Elvin Eric Carrasco Saravia",
    course: "09113 · Herramientas DevOps",
    activity: "Despliegue de Nginx y Node.js mediante una imagen generada por Packer",
    platform: cloud.platform,
    instanceId: cloud.instanceId,
    instanceName: cloud.instanceName,
    region: cloud.region,
    zone: cloud.zone,
    operatingSystem: readOsRelease(),
    nodeVersion: process.version,
    nginxVersion: versionMatch
      ? `nginx/${versionMatch[1]}`
      : (nginxVersion || "No detectada"),
    nginxActive: nginxService === "active",
    nodeActive: true
  };
}

const contentTypes = {
  ".html": "text/html; charset=utf-8",
  ".css": "text/css; charset=utf-8",
  ".js": "application/javascript; charset=utf-8",
  ".json": "application/json; charset=utf-8",
  ".svg": "image/svg+xml"
};

function send(res, status, type, body) {
  res.writeHead(status, {
    "Content-Type": type,
    "Cache-Control": "no-store",
    "X-Content-Type-Options": "nosniff"
  });
  res.end(body);
}

const server = http.createServer(async (req, res) => {
  const url = new URL(req.url, `http://${req.headers.host || "localhost"}`);

  if (url.pathname === "/api/status") {
    const status = await getStatus();
    return send(res, 200, contentTypes[".json"], JSON.stringify(status));
  }

  if (url.pathname === "/health") {
    return send(res, 200, contentTypes[".json"], JSON.stringify({ status: "ok" }));
  }

  const requested = url.pathname === "/" ? "index.html" : url.pathname.replace(/^\/+/, "");
  const filePath = path.resolve(PUBLIC_DIR, requested);
  if (!filePath.startsWith(PUBLIC_DIR + path.sep)) {
    return send(res, 403, "text/plain; charset=utf-8", "Forbidden");
  }

  fs.readFile(filePath, (error, data) => {
    if (error) return send(res, 404, "text/plain; charset=utf-8", "Not found");
    const type = contentTypes[path.extname(filePath)] || "application/octet-stream";
    send(res, 200, type, data);
  });
});

server.listen(PORT, "127.0.0.1", () => {
  console.log(`Aplicación UNIR disponible en http://127.0.0.1:${PORT}`);
});
