import { useState } from 'react'
import {
  Sparkles, ImagePlus, Upload, Download, ScanFace,
  Settings2, Trash2, LoaderCircle, CheckCircle2,
  AlertCircle, Layers3
} from 'lucide-react'

const API = import.meta.env.VITE_API_URL

export default function App() {
  const [file, setFile] = useState(null)
  const [preview, setPreview] = useState('')
  const [count, setCount] = useState(5)
  const [results, setResults] = useState([])
  const [variationLabels, setVariationLabels] = useState([])
  const [prediction, setPrediction] = useState(null)
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState('')

  function handleUpload(e) {
    const selected = e.target.files?.[0]
    if (!selected) return

    if (!['image/jpeg', 'image/png'].includes(selected.type)) {
      setError('Please upload a JPG or PNG image.')
      return
    }

    if (selected.size > 10 * 1024 * 1024) {
      setError('Image must be smaller than 10 MB.')
      return
    }

    setFile(selected)
    setPreview(URL.createObjectURL(selected))
    setResults([])
    setPrediction(null)
    setError('')
  }

  function clearImage() {
    if (preview) URL.revokeObjectURL(preview)
    setFile(null)
    setPreview('')
    setResults([])
    setPrediction(null)
    setError('')
  }

  async function generate() {
    if (!file) return

    setLoading(true)
    setError('')
    setResults([])
    setPrediction(null)

    try {
      const form = new FormData()
      form.append('file', file)
      form.append('count', String(count))

      const response = await fetch(`${API}/api/process`, {
        method: 'POST',
        body: form
      })

      const data = await response.json()

      if (!response.ok) {
        throw new Error(data.detail || 'Processing failed.')
      }

      setResults(data.variations || [])
      setVariationLabels(data.variation_labels || [])
      setPrediction(data.prediction || null)
    } catch (err) {
      setError(err.message || 'Cannot connect to the backend. Check that FastAPI is running.')
    } finally {
      setLoading(false)
    }
  }

  function downloadImage(src, name) {
    const link = document.createElement('a')
    link.href = src
    link.download = name
    link.click()
  }

  return (
    <div className="min-h-screen bg-[#f7f9fc]">
      <header className="sticky top-0 z-20 border-b border-slate-200 bg-white/95">
        <div className="mx-auto flex h-[76px] max-w-[1440px] items-center justify-between px-5 md:px-10">
          <div className="flex items-center gap-3">
            <div className="flex h-11 w-11 items-center justify-center rounded-2xl bg-[#123b50] text-white">
              <Sparkles size={22}/>
            </div>
            <div>
              <h1 className="text-lg font-bold text-[#15394b]">SkinAugment AI</h1>
              <p className="text-[10px] uppercase tracking-[2px] text-slate-400">Image Intelligence</p>
            </div>
          </div>
          <nav className="hidden gap-8 text-sm font-medium text-slate-500 md:flex">
            <a href="#workspace" className="text-teal-700">Workspace</a>
            <a href="#results">Results</a>
            <a href="#about">About</a>
          </nav>
          <div className="rounded-full bg-emerald-50 px-4 py-2 text-xs font-semibold text-emerald-700">
            ● Research Workspace
          </div>
        </div>
      </header>

      <main className="mx-auto max-w-[1440px] px-5 py-10 md:px-10">
        <section className="mb-10">
          <div className="mb-4 inline-flex items-center gap-2 rounded-full border border-teal-100 bg-teal-50 px-4 py-2 text-xs font-semibold text-teal-800">
            <Sparkles size={14}/> AI-POWERED IMAGE AUGMENTATION
          </div>
          <h2 className="text-4xl font-bold leading-tight tracking-tight text-[#17394b] md:text-5xl">
            Transform images.<br/>
            <span className="text-[#16878a]">Explore variations.</span>
          </h2>
          <p className="mt-4 max-w-2xl text-sm leading-7 text-slate-500 md:text-base">
            Generate realistic skincare photo variations and explore image classification
            using our machine learning model.
          </p>
        </section>

        <section id="workspace" className="grid gap-6 lg:grid-cols-[1.65fr_0.8fr]">
          <div className="rounded-3xl border border-slate-200 bg-white p-5 shadow-sm md:p-8">
            <div className="mb-7 flex items-center justify-between">
              <div>
                <h3 className="flex items-center gap-2 text-sm font-bold text-[#17394b]">
                  <ImagePlus size={19} className="text-teal-700"/> Image workspace
                </h3>
                <p className="mt-1 text-xs text-slate-400">Upload your original skincare photograph</p>
              </div>
              <span className="rounded-full bg-slate-100 px-3 py-1.5 text-[10px] font-semibold text-slate-500">STEP 01</span>
            </div>

            {!preview ? (
              <label className="flex min-h-[330px] cursor-pointer flex-col items-center justify-center rounded-2xl border-2 border-dashed border-teal-300 bg-[#fbfcfe] px-5 text-center hover:bg-teal-50/30">
                <input type="file" accept="image/png,image/jpeg" className="hidden" onChange={handleUpload}/>
                <div className="mb-5 flex h-16 w-16 items-center justify-center rounded-2xl bg-teal-50 text-teal-700">
                  <Upload size={27}/>
                </div>
                <h3 className="font-bold text-[#17394b]">Upload your image</h3>
                <p className="mt-2 text-sm text-slate-400">Click to browse and select an image</p>
                <span className="mt-5 rounded-xl bg-[#173f50] px-6 py-3 text-xs font-semibold text-white">Choose Image</span>
                <p className="mt-4 text-[11px] text-slate-400">JPG, JPEG or PNG · Maximum 10 MB</p>
              </label>
            ) : (
              <div className="rounded-2xl border border-slate-200 bg-slate-50 p-4">
                <div className="flex items-center justify-between pb-4">
                  <div>
                    <p className="text-sm font-semibold text-slate-700">Original image</p>
                    <p className="mt-1 max-w-[220px] truncate text-xs text-slate-400">{file?.name}</p>
                  </div>
                  <button onClick={clearImage} className="flex items-center gap-1 rounded-lg border bg-white px-3 py-2 text-xs text-slate-500 hover:text-red-600">
                    <Trash2 size={14}/> Remove
                  </button>
                </div>
                <div className="flex min-h-[270px] items-center justify-center overflow-hidden rounded-xl bg-white">
                  <img src={preview} alt="Original skincare" className="max-h-[370px] max-w-full object-contain"/>
                </div>
              </div>
            )}

            <div className="mt-6 flex items-center justify-between text-xs text-slate-400">
              <span>Supported formats: JPG, JPEG, PNG</span>
              <span>Maximum 10 variations</span>
            </div>
          </div>

          <aside className="space-y-6">
            <div className="rounded-3xl border border-slate-200 bg-white p-6 shadow-sm">
              <div className="mb-6 flex items-center justify-between">
                <h3 className="flex items-center gap-2 text-sm font-bold text-[#17394b]">
                  <Settings2 size={18} className="text-teal-700"/> Generation settings
                </h3>
                <span className="text-[10px] font-semibold text-slate-400">STEP 02</span>
              </div>

              <label className="text-sm font-semibold text-slate-700">Number of variations</label>
              <div className="mt-4 flex justify-between text-xs text-slate-400">
                <span>Select output count</span>
                <strong className="rounded-lg bg-teal-50 px-3 py-1.5 text-sm text-teal-800">{count}</strong>
              </div>
              <input type="range" min="1" max="10" value={count} onChange={e => setCount(Number(e.target.value))} className="mt-4 w-full accent-teal-700"/>
              <div className="mt-2 flex justify-between text-[10px] text-slate-400">
                <span>1 image</span><span>10 images</span>
              </div>

              <div className="my-6 border-t border-slate-100"/>
              <div className="space-y-3 text-xs text-slate-500">
                <div className="flex justify-between"><span>Rotation</span><strong>Mild variation</strong></div>
                <div className="flex justify-between"><span>Lighting</span><strong>Variable</strong></div>
                <div className="flex justify-between"><span>Colour</span><strong>Variable</strong></div>
                <div className="flex justify-between"><span>Camera effects</span><strong>Blur / noise</strong></div>
              </div>

              <button onClick={generate} disabled={!file || loading} className="mt-7 flex w-full items-center justify-center gap-2 rounded-xl bg-[#17495a] px-5 py-4 text-sm font-semibold text-white hover:bg-[#116c72] disabled:cursor-not-allowed disabled:opacity-40">
                {loading ? <><LoaderCircle className="animate-spin" size={18}/> Processing...</> : <><Sparkles size={17}/> Generate variations</>}
              </button>
              <p className="mt-3 text-center text-[10px] text-slate-400">
                {loading ? 'Running image augmentation and classification...' : 'Powered by your existing Python backend'}
              </p>
            </div>

            <div className="rounded-3xl bg-[#173e50] p-6 text-white">
              <div className="mb-4 flex items-center gap-2 text-sm font-semibold">
                <ScanFace size={19}/> Classification model
              </div>
              <p className="text-2xl font-bold">EfficientNet-B0</p>
              <p className="mt-2 text-xs leading-6 text-slate-300">Five-category skincare image classification.</p>
              <div className="mt-5 flex flex-wrap gap-2">
                {['Acne','Blackheads','Dark Spots','Pores','Wrinkles'].map(label => (
                  <span key={label} className="rounded-full border border-white/15 bg-white/10 px-3 py-1.5 text-[10px]">{label}</span>
                ))}
              </div>
              <div className="mt-5 flex items-center justify-between border-t border-white/15 pt-4">
                <span className="text-xs text-slate-300">Model status</span>
                <span className="rounded-full bg-emerald-300/15 px-3 py-1.5 text-[10px] font-semibold text-emerald-200">Connected</span>
              </div>
            </div>
          </aside>
        </section>

        {error && (
          <div className="mt-6 flex items-start gap-3 rounded-2xl border border-red-200 bg-red-50 p-4 text-sm text-red-700">
            <AlertCircle size={19} className="mt-0.5 shrink-0"/>
            {error}
          </div>
        )}

        {prediction && (
          <section className="mt-8 rounded-3xl border border-teal-100 bg-white p-6 shadow-sm md:p-8">
            <div className="flex items-center gap-2 text-sm font-bold text-[#17394b]">
              <CheckCircle2 className="text-teal-700"/> Classification result
            </div>
            <div className="mt-5 flex flex-wrap items-end justify-between gap-4">
              <div>
                <p className="text-xs text-slate-400">Predicted category</p>
                <h3 className="mt-1 text-3xl font-bold capitalize text-[#16878a]">{prediction.label}</h3>
              </div>
              <div>
                <p className="text-xs text-slate-400">Model confidence</p>
                <p className="mt-1 text-2xl font-bold text-[#17394b]">
                  {(prediction.confidence * 100).toFixed(2)}%
                </p>
              </div>
            </div>
            {prediction.scores && (
              <div className="mt-6 space-y-4">
                {Object.entries(prediction.scores).map(([name, score]) => (
                  <div key={name}>
                    <div className="mb-1 flex justify-between text-xs capitalize text-slate-600">
                      <span>{name}</span><strong>{(score * 100).toFixed(2)}%</strong>
                    </div>
                    <div className="h-2 overflow-hidden rounded-full bg-slate-100">
                      <div className="h-full rounded-full bg-teal-600" style={{width: `${score * 100}%`}}/>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </section>
        )}

        {results.length > 0 && (
          <section id="results" className="mt-10 rounded-3xl border border-slate-200 bg-white p-6 shadow-sm md:p-8">
            <div className="mb-6 flex flex-wrap items-center justify-between gap-3">
              <div>
                <h3 className="flex items-center gap-2 text-lg font-bold text-[#17394b]">
                  <Layers3 className="text-teal-700"/> Generated variations
                </h3>
                <p className="mt-1 text-xs text-slate-400">{results.length} augmented images generated successfully</p>
              </div>
              <button onClick={() => results.forEach((src, i) => downloadImage(src, `skinaugment_variation_${i + 1}.jpg`))} className="flex items-center gap-2 rounded-xl bg-[#17495a] px-4 py-3 text-xs font-semibold text-white">
                <Download size={15}/> Download all
              </button>
            </div>
            <div className="grid grid-cols-2 gap-4 md:grid-cols-3 lg:grid-cols-5">
              {results.map((src, i) => (
                <div key={i} className="overflow-hidden rounded-2xl border border-slate-200 bg-slate-50">
                  <img src={src} alt={`Augmented variation ${i + 1}`} className="aspect-square w-full object-cover"/>
                  <div className="flex items-center justify-between p-3">
                    <div className="min-w-0">
                      <p className="text-xs font-semibold text-slate-700">Variation {i + 1}</p>
                      <p className="mt-1 text-[10px] leading-5 text-slate-500">
                        {(variationLabels[i] || []).join(" · ")}
                      </p>
                    </div>
                    <button onClick={() => downloadImage(src, `skinaugment_variation_${i + 1}.jpg`)} title="Download image" className="rounded-lg p-2 text-teal-700 hover:bg-teal-50">
                      <Download size={16}/>
                    </button>
                  </div>
                </div>
              ))}
            </div>
          </section>
        )}

        <section id="about" className="mt-10 rounded-3xl border border-slate-200 bg-white p-6 md:p-8">
          <h3 className="text-lg font-bold text-[#17394b]">About SkinAugment AI</h3>
          <p className="mt-3 max-w-4xl text-sm leading-7 text-slate-500">
            SkinAugment AI is a consumer skincare photo augmentation research project.
            It explores how realistic image variations can help improve the robustness of
            image classification models under different visual conditions. It is not a medical diagnostic system.
          </p>
        </section>
      </main>

      <footer className="mt-10 border-t border-slate-200 bg-white px-5 py-7 text-center text-xs text-slate-400">
        © 2026 SkinAugment AI · Generative AI Project
      </footer>
    </div>
  )
}
