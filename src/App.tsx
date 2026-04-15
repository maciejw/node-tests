import React from "react";

const features = [
  "React 19 with TypeScript",
  "Webpack production build",
  "Standalone dist output",
  "Docker-ready static serving",
];

export default function App() {
  return (
    <main className="page-shell">
      <section className="hero">
        <p className="eyebrow">Sample frontend</p>
        <h1>React app bundled into a portable dist folder.</h1>
        <p className="intro">
          Build once, then serve the generated files from any static host or the
          included Docker image.
        </p>
      </section>

      <section className="card-grid" aria-label="Included features">
        {features.map((feature) => (
          <article className="feature-card" key={feature}>
            <span className="feature-dot" aria-hidden="true" />
            <h2>{feature}</h2>
          </article>
        ))}
      </section>
    </main>
  );
}
