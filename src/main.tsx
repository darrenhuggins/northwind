import { createRoot } from "react-dom/client";
import { HashRouter } from "react-router-dom";
import App from "./App";
import { UserProvider } from "./user";
import { VerticalProvider } from "./vertical";
import { buildId } from "./pendo-build.js";
import "./styles.css";

// Boot Novus by Pendo once, anonymously. The signed-in persona is registered later with pendo.identify in App.
pendo.initialize({ buildId, visitor: { id: "" } });

createRoot(document.getElementById("root")!).render(
  <HashRouter><VerticalProvider><UserProvider><App /></UserProvider></VerticalProvider></HashRouter>
);
