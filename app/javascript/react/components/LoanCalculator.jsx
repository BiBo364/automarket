import { useId, useMemo, useState } from "react"

const vnd = new Intl.NumberFormat("vi-VN", { style: "currency", currency: "VND", maximumFractionDigits: 0 })

// Monthly instalment for a fixed-rate car loan: P = L·r / (1 − (1 + r)^−n).
export function monthlyPayment(loan, annualRatePercent, months) {
  if (loan <= 0) return 0
  const r = annualRatePercent / 100 / 12
  if (r === 0) return loan / months
  return (loan * r) / (1 - Math.pow(1 + r, -months))
}

export default function LoanCalculator({ price }) {
  const [downPercent, setDownPercent] = useState(30)
  const [months, setMonths] = useState(60)
  const [rate, setRate] = useState(9.5)
  const ids = { down: useId(), months: useId(), rate: useId() }

  const loan = Math.round(price * (1 - downPercent / 100))
  const payment = useMemo(() => monthlyPayment(loan, rate, months), [loan, rate, months])

  return (
    <div className="vstack gap-2 small">
      <div>
        <label htmlFor={ids.down} className="form-label mb-0 d-flex justify-content-between">
          <span>Down payment</span>
          <span className="fw-semibold">{downPercent}% · {vnd.format(price * downPercent / 100)}</span>
        </label>
        <input id={ids.down} type="range" className="form-range" min="0" max="80" step="5" value={downPercent}
               onChange={(e) => setDownPercent(Number(e.target.value))} />
      </div>
      <div className="row g-2">
        <div className="col-6">
          <label htmlFor={ids.months} className="form-label mb-0">Term</label>
          <select id={ids.months} className="form-select form-select-sm" value={months} onChange={(e) => setMonths(Number(e.target.value))}>
            {[12, 24, 36, 48, 60, 72, 84].map((m) => <option key={m} value={m}>{m / 12} years</option>)}
          </select>
        </div>
        <div className="col-6">
          <label htmlFor={ids.rate} className="form-label mb-0">Interest (%/year)</label>
          <input id={ids.rate} type="number" className="form-control form-control-sm" min="0" max="30" step="0.1" value={rate}
                 onChange={(e) => setRate(Math.max(0, Number(e.target.value)))} />
        </div>
      </div>
      <div className="border rounded p-2 bg-body-tertiary" aria-live="polite">
        <div className="text-body-secondary">Estimated monthly payment</div>
        <div className="fs-4 fw-bold text-primary">{vnd.format(Math.round(payment))}</div>
        <div className="text-body-secondary">Loan {vnd.format(loan)} · total interest {vnd.format(Math.max(0, Math.round(payment * months - loan)))}</div>
      </div>
    </div>
  )
}
