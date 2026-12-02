import React from "react"

export default function Layout({ title, description, children}: { title: string, description: string, children: React.ReactNode}) {
  return (
    <section className="demo-stage" aria-label={title}>
      <header className="demo-stage__header">
        <h1 className="demo-stage__title">
          {title}
        </h1>
        <p className="demo-stage__description">
          {description}
        </p>
      </header>
      <div className="demo-stage__canvas">
        {children}
      </div>
    </section>
  )
}
