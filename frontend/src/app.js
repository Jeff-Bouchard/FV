import React, { useState } from 'react';

function App() {
  const [file, setFile] = useState(null);
  const [result, setResult] = useState('');
  const [loading, setLoading] = useState(false);

  const submitFile = async () => {
    if (!file) return;
    setLoading(true);
    const formData = new FormData();
    formData.append('file', file);
    const res = await fetch('/validate', { method: 'POST', body: formData });
    const txt = await res.text();
    setResult(txt);
    setLoading(false);
  };

  return (
    <div style={{ padding: 24, maxWidth: 500, margin: 'auto' }}>
      <h1>Emercoin File Validator</h1>
      <input type="file" onChange={e => setFile(e.target.files[0])} />
      <button onClick={submitFile} disabled={!file || loading}>
        {loading ? "Validating..." : "Validate"}
      </button>
      {result && <pre>{result}</pre>}
    </div>
  );
}

export default App;
