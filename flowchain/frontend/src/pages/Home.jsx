// frontend/src/pages/Home.jsx
function Home() {
  return (
    <div className="container mx-auto px-4 py-12">
      <div className="max-w-4xl mx-auto text-center">
        <h1 className="text-5xl font-bold text-gray-900 mb-4">
          FlowChain
        </h1>
        <p className="text-xl text-gray-600 mb-8">
          Liquid Democracy Platform - Vote directly or delegate to experts
        </p>
        <div className="card max-w-2xl mx-auto">
          <h2 className="text-2xl font-semibold mb-4">Coming Soon</h2>
          <p className="text-gray-600">
            We're building the future of participatory democracy. 
            Create proposals, vote, and delegate your voting power to trusted experts.
          </p>
        </div>
      </div>
    </div>
  );
}

export default Home;
