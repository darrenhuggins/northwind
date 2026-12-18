import { createRoot } from "react-dom/client";
import { HashRouter } from "react-router-dom";
import App from "./App";
import { UserProvider } from "./user";
import { VerticalProvider } from "./vertical";
import { buildId } from "./pendo-build.js";
import "./styles.css";

// Boot Novus once with an anonymous visitor. App identifies the persona after sign-in.
pendo.initialize({ buildId, visitor: { id: "" } });

createRoot(document.getElementById("root")!).render(
  <HashRouter><VerticalProvider><UserProvider><App /></UserProvider></VerticalProvider></HashRouter>
);
