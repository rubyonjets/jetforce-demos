export const dynamic = "force-dynamic";

export default function Home() {
  const renderedAt = new Date().toISOString();

  return (
    <main>
      <h1>Hello from Next.js on ECS with Jetforce!</h1>
      <p>Server rendered at <time dateTime={renderedAt}>{renderedAt}</time>.</p>
    </main>
  );
}
