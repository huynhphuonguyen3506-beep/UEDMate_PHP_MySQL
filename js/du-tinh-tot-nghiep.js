/* Tự thêm giao diện vào trang GPA nếu trang chưa có. */
(function () {
  if (typeof document === 'undefined') return;

  if (!document.getElementById('goal-style-inline')) {
    const style = document.createElement('style');
    style.id = 'goal-style-inline';

    style.textContent = `
      .gpa-goal {
        padding: 1.5rem;
      }

      .goal-heading {
        display: flex;
        justify-content: space-between;
        align-items: flex-start;
        gap: 1rem;
        margin-bottom: 1.2rem;
      }

      .goal-heading h2 {
        margin: .35rem 0 .4rem;
        color: #103d68;
        font-size: 1.35rem;
      }

      .goal-heading p {
        margin: 0;
        color: #536b80;
      }

      .goal-eyebrow {
        color: #a56300;
        font-size: .7rem;
        font-weight: 800;
        letter-spacing: .08em;
      }

      .goal-total {
        flex: none;
        color: #125483;
        background: #edf6fb;
        border: 1px solid #d4e8f1;
        border-radius: 999px;
        padding: .4rem .7rem;
        font-size: .8rem;
        font-weight: 750;
      }

      .goal-fields {
        display: grid;
        grid-template-columns: repeat(3, minmax(0, 1fr));
        gap: 1rem;
      }

      .goal-fields label {
        font-weight: 700;
        color: #183e60;
      }

      .goal-fields input,
      .goal-fields select {
        width: 100%;
        min-width: 0;
        min-height: 48px;
        padding: .65rem .75rem;
        background: #fff;
        border: 1px solid #c9d8e4;
        border-radius: 10px;
        color: #183e60;
        font: inherit;
      }

      .goal-fields input:focus,
      .goal-fields select:focus {
        outline: 3px solid #bbd9f2;
        border-color: #1c5c90;
      }

      .goal-field-hint,
      .goal-hint {
        color: #60788a;
        font-size: .84rem;
      }

      .goal-hint {
        margin: 1rem 0;
      }

      .goal-error {
        color: #a52217;
        background: #fff1ef;
        border: 1px solid #ffd1c9;
        border-radius: 10px;
        padding: .7rem .85rem;
        margin: 1rem 0 0;
      }

      .goal-result {
        margin-top: 1.4rem;
        border-top: 1px solid #dde8ef;
        padding-top: 1.25rem;
      }

      .goal-result[hidden],
      .goal-error[hidden] {
        display: none;
      }

      .goal-metrics {
        display: grid;
        grid-template-columns: repeat(3, minmax(0, 1fr));
        gap: .65rem;
        margin-bottom: 1rem;
      }

      .goal-metrics > div {
        background: #f2f7fa;
        border-radius: 10px;
        padding: .8rem;
      }

      .goal-metrics span,
      .goal-metrics strong {
        display: block;
      }

      .goal-metrics span {
        color: #647b8d;
        font-size: .8rem;
      }

      .goal-metrics strong {
        color: #123f6c;
        font-size: 1.1rem;
      }

      .goal-state {
        padding: 1rem;
        border-radius: 10px;
        margin-bottom: 1rem;
      }

      .goal-state p {
        margin: .35rem 0 0;
      }

      .goal-state.success {
        color: #165a45;
        background: #edf8f3;
        border: 1px solid #c5e9d9;
      }

      .goal-state.warning {
        color: #755113;
        background: #fff8e9;
        border: 1px solid #f5dea4;
      }

      .goal-result h3 {
        margin: 1rem 0 .5rem;
        color: #123f6c;
        font-size: 1.05rem;
      }

      .goal-plans {
        display: grid;
        gap: .55rem;
        margin: .65rem 0;
        padding: 0;
        list-style: none;
      }

      .goal-plans li {
        display: flex;
        justify-content: space-between;
        align-items: flex-start;
        gap: .8rem;
        border: 1px solid #e1eaf1;
        border-radius: 10px;
        padding: .8rem;
      }

      .goal-plans li > span {
        color: #526f84;
        font-size: .9rem;
      }

      .goal-plans li > div {
        text-align: right;
        color: #143f68;
      }

      .goal-plans small {
        display: block;
        color: #62798a;
        margin-top: .15rem;
      }

      .goal-mini,
      .goal-result-note {
        color: #576e80;
        font-size: .88rem;
      }

      .goal-result-note {
        padding: .85rem 1rem;
        background: #f5f8fa;
        border-radius: 10px;
      }

      .goal-policy {
        margin-top: 1.2rem;
        color: #526b80;
        font-size: .88rem;
      }

      .goal-policy summary {
        cursor: pointer;
        color: #155785;
        font-weight: 700;
      }

      .goal-policy div {
        padding-top: .7rem;
      }

      .goal-policy p {
        margin-bottom: .6rem;
      }

      @media (max-width: 720px) {
        .goal-fields {
          grid-template-columns: 1fr;
        }

        .goal-heading {
          flex-wrap: wrap;
        }
      }

      @media (max-width: 430px) {
        .gpa-goal {
          padding: 1.05rem;
        }

        .goal-metrics {
          grid-template-columns: 1fr 1fr;
        }

        .goal-plans li {
          flex-direction: column;
          gap: .25rem;
        }

        .goal-plans li > div {
          text-align: left;
        }
      }
    `;

    document.head.appendChild(style);
  }

  if (!document.getElementById('goal-form')) {
    const area =
      document.querySelector('#main .page-content.stack') ||
      document.querySelector('main');

    if (!area) return;

    const panel = document.createElement('section');
    panel.className = 'card gpa-goal';
    panel.setAttribute('aria-labelledby', 'goal-title');

    panel.innerHTML = `
      <div class="goal-heading">
        <div>
          <span class="goal-eyebrow">LẬP KẾ HOẠCH HỌC TẬP</span>
          <h2 id="goal-title">Dự tính mục tiêu tốt nghiệp</h2>
          <p>
            Chọn mục tiêu và xem gợi ý điểm cho các tín chỉ còn lại
            trong chương trình giả định 130 tín chỉ.
          </p>
        </div>
        <span class="goal-total">130 tín chỉ</span>
      </div>

      <form id="goal-form" novalidate>
        <div class="goal-fields">
          <div class="form-group">
            <label for="goal-credits">Số tín chỉ đã tích lũy</label>
            <input
              id="goal-credits"
              type="number"
              min="0"
              max="130"
              step="1"
              inputmode="numeric"
              placeholder="Ví dụ: 80"
              required
              aria-describedby="goal-hint"
            >
            <span class="goal-field-hint">
              Số tín chỉ được tính vào GPA
            </span>
          </div>

          <div class="form-group">
            <label for="goal-gpa">GPA tích lũy hệ 4</label>
            <input
              id="goal-gpa"
              type="text"
              inputmode="decimal"
              placeholder="Ví dụ: 3,00"
              required
              aria-describedby="goal-hint"
            >
            <span class="goal-field-hint">Nhập từ 0 đến 4</span>
          </div>

          <div class="form-group">
            <label for="goal-target">Mục tiêu tốt nghiệp</label>
            <select id="goal-target" required>
              <option value="">Chọn mục tiêu</option>
              <option value="trungbinh">Trung bình · từ 2,00</option>
              <option value="kha">Khá · từ 2,50</option>
              <option value="gioi">Giỏi · từ 3,20</option>
              <option value="xuatsac">Xuất sắc · từ 3,60</option>
            </select>
            <span class="goal-field-hint">Theo ngưỡng GPA hệ 4</span>
          </div>
        </div>

        <p id="goal-hint" class="goal-hint">
          Nhập theo bảng điểm; kết quả được tính dựa trên GPA đã nhập
          và giả định 130 tín chỉ đều tính GPA.
        </p>

        <button class="btn btn-accent" type="submit">
          Tính mục tiêu tốt nghiệp
        </button>

        <p id="goal-error" class="goal-error" role="alert" hidden></p>
      </form>

      <div id="goal-result" class="goal-result" aria-live="polite" hidden></div>

      <details class="goal-policy">
        <summary>Quy định và lưu ý khi xem kết quả</summary>

        <div>
          <p>
            Hạng theo GPA: Trung bình từ 2,00; Khá từ 2,50;
            Giỏi từ 3,20; Xuất sắc từ 3,60.
            Còn có các điều kiện tốt nghiệp khác.
          </p>

          <p>
            Với chương trình 130 tín chỉ, nếu tổng tín chỉ của các học phần
            học lại từ 7 tín chỉ trở lên, hạng tốt nghiệp theo GPA thuộc
            Giỏi hoặc Xuất sắc bị giảm một mức. Kỷ luật từ mức cảnh cáo
            trở lên cũng là một trường hợp bị giảm hạng.
            Công cụ chưa biết lịch sử học lại và kỷ luật của bạn.
          </p>

          <p>
            Số tín chỉ cải thiện chỉ là tình huống giả định.
            Hãy đối chiếu bảng điểm và xác nhận với Phòng Đào tạo
            cách tính học lại để cải thiện đối với khóa của bạn.
          </p>

          <p>
            Nguồn:
            <a
              href="https://daotao.ued.udn.vn/wp-content/uploads/2018/02/2021-930_QD1586-QuyDinh-DaoTao-TrinhDo-DaiHoc.pdf"
              target="_blank"
              rel="noopener noreferrer"
            >
              Quyết định 1586/QĐ-ĐHSP, Điều 8 và 13 ↗
            </a>;
            kiểm tra thêm
            <a
              href="https://daotao.ued.udn.vn/quy-dinh-ve-dao-tao/"
              target="_blank"
              rel="noopener noreferrer"
            >
              các văn bản điều chỉnh
            </a>
            áp dụng cho khóa học.
          </p>
        </div>
      </details>
    `;

    const table = area.querySelector('details.card');

    if (table) {
      area.insertBefore(panel, table);
    } else {
      area.appendChild(panel);
    }
  }
})();

/* Dự tính GPA tốt nghiệp. Không lưu dữ liệu. */
(function (root, factory) {
  'use strict';

  const api = factory();

  if (typeof module === 'object' && module.exports) {
    module.exports = api;
  }

  if (root && root.document) {
    api.init(root.document);
  }
})(
  typeof globalThis !== 'undefined' ? globalThis : this,
  function () {
    'use strict';

    const TOTAL = 130;

    const GOALS = {
      trungbinh: { name: 'Trung bình', score: 200 },
      kha: { name: 'Khá', score: 250 },
      gioi: { name: 'Giỏi', score: 320 },
      xuatsac: { name: 'Xuất sắc', score: 360 }
    };

    const DEFAULTS = [
      { grade: 'B+', score: 350 },
      { grade: 'B', score: 300 },
      { grade: 'C+', score: 250 },
      { grade: 'C', score: 200 },
      { grade: 'D+', score: 150 },
      { grade: 'D', score: 100 }
    ];

    const IMPROVEMENTS = [
      { from: 'D', old: 100, to: 'C', next: 200 },
      { from: 'D', old: 100, to: 'B', next: 300 },
      { from: 'D', old: 100, to: 'A/A+', next: 400 },
      { from: 'C', old: 200, to: 'B', next: 300 },
      { from: 'C', old: 200, to: 'A/A+', next: 400 },
      { from: 'B', old: 300, to: 'A/A+', next: 400 }
    ];

    const fmt = (value, decimals) =>
      Number(value).toFixed(decimals).replace('.', ',');

    const ceilRatio = (top, bottom) =>
      Math.max(0, Math.ceil(top / bottom - 1e-12));

    function calculate(rawCredits, rawGpa, target) {
      const creditText = String(
        rawCredits == null ? '' : rawCredits
      ).trim();

      const gradeText = String(
        rawGpa == null ? '' : rawGpa
      ).trim();

      if (!/^\d+$/.test(creditText)) {
        return {
          error: 'Hãy nhập số tín chỉ đã tích lũy là số nguyên từ 0 đến 130.'
        };
      }

      const credits = Number(creditText);

      if (
        !Number.isSafeInteger(credits) ||
        credits < 0 ||
        credits > TOTAL
      ) {
        return {
          error: 'Số tín chỉ đã tích lũy phải từ 0 đến 130.'
        };
      }

      if (!/^(?:[0-3](?:[.,]\d{1,2})?|4(?:[.,]0{1,2})?)$/.test(gradeText)) {
        return {
          error: 'Hãy nhập GPA từ 0 đến 4, tối đa 2 chữ số sau dấu phẩy.'
        };
      }

      const gpa = Number(gradeText.replace(',', '.'));

      if (credits === 0 && gpa !== 0) {
        return {
          error: 'Nếu chưa tích lũy tín chỉ nào, hãy nhập GPA là 0.'
        };
      }

      if (!Object.prototype.hasOwnProperty.call(GOALS, target)) {
        return {
          error: 'Hãy chọn mục tiêu tốt nghiệp.'
        };
      }

      const goal = GOALS[target];
      const gpa100 = Math.round(gpa * 100);
      const remaining = TOTAL - credits;
      const earned = credits * gpa100;
      const required = TOTAL * goal.score;
      const maxScore = earned + remaining * 400;

      const common = {
        credits,
        gpa,
        goal,
        remaining,
        maxGpa: maxScore / (TOTAL * 100)
      };

      if (remaining === 0 && earned >= required) {
        return Object.assign(common, {
          status: 'complete'
        });
      }

      if (maxScore >= required) {
        const plans = [];
        const seen = new Set();

        for (const base of DEFAULTS) {
          const a = ceilRatio(
            required - earned - base.score * remaining,
            400 - base.score
          );

          if (a > remaining) continue;

          const b = remaining - a;

          const key =
            b === 0
              ? 'all-a'
              : a + '-' + base.grade + '-' + b;

          if (seen.has(key)) continue;

          seen.add(key);

          plans.push({
            a,
            other: b,
            grade: base.grade,
            finalGpa:
              (earned + a * 400 + b * base.score) /
              (TOTAL * 100)
          });
        }

        return Object.assign(common, {
          status: 'possible',
          plans,
          requiredAverage: Math.max(
            0,
            (required - earned) / (remaining * 100)
          )
        });
      }

      /*
       * GPA đầu vào thường đã được làm tròn.
       * Không suy diễn chính xác điểm từng môn.
       */
      const lowerPossibleTotal = Math.max(
        0,
        earned - credits * 0.5
      );

      const upperPossibleTotal = Math.min(
        credits * 400,
        earned + credits * 0.5
      );

      const deficit = required - maxScore;

      const improvements = IMPROVEMENTS.map(prior => {
        const gain = prior.next - prior.old;
        const count = ceilRatio(deficit, gain);
        const minTotal = count * prior.old;

        const maxTotal =
          credits * 400 - count * (400 - prior.old);

        if (
          count === 0 ||
          count > credits ||
          minTotal > upperPossibleTotal ||
          maxTotal < lowerPossibleTotal
        ) {
          return null;
        }

        return {
          count,
          from: prior.from,
          to: prior.to,
          finalGpa:
            (maxScore + count * gain) /
            (TOTAL * 100)
        };
      })
        .filter(Boolean)
        .sort(
          (a, b) =>
            a.count - b.count ||
            a.from.localeCompare(b.from)
        );

      return Object.assign(common, {
        status: 'improve',
        improvements
      });
    }

    function render(data) {
      const goalText = data.goal.name;

      const overview = `
        <div class="goal-metrics">
          <div>
            <span>Đã tích lũy</span>
            <strong>${data.credits} tín chỉ</strong>
          </div>

          <div>
            <span>Còn lại</span>
            <strong>${data.remaining} tín chỉ</strong>
          </div>

          <div>
            <span>Mục tiêu GPA</span>
            <strong>${fmt(data.goal.score / 100, 2)}</strong>
          </div>
        </div>
      `;

      const assumptions = `
        <p class="goal-result-note">
          Đây là ước tính theo GPA đã nhập, giả định 130 tín chỉ
          đều tính GPA. GPA nhập có thể đã làm tròn; số tín chỉ
          của từng môn có thể khiến phương án thực tế khác đi.
          Hạng chính thức còn phụ thuộc điều kiện tốt nghiệp
          và lịch sử học lại, kỷ luật.
        </p>
      `;

      if (data.status === 'complete') {
        return (
          overview +
          `
            <div class="goal-state success">
              <strong>
                GPA hiện tại đã đạt ngưỡng ${goalText}.
              </strong>
              <p>
                Bạn đã nhập đủ 130 tín chỉ. Hãy đối chiếu bảng điểm
                và các điều kiện xét tốt nghiệp của Trường.
              </p>
            </div>
          ` +
          assumptions
        );
      }

      if (data.status === 'possible') {
        const suggestions = data.plans
          .map((plan, i) => {
            const parts = [];

            if (plan.a) {
              parts.push(
                `<strong>${plan.a} tín chỉ A/A+</strong>`
              );
            }

            if (plan.other) {
              parts.push(
                `<strong>${plan.other} tín chỉ ${plan.grade}</strong>`
              );
            }

            return `
              <li>
                <span>Phương án ${i + 1}</span>
                <div>
                  ${parts.join(' + ')}
                  <small>
                    GPA dự kiến: ${fmt(plan.finalGpa, 2)}
                  </small>
                </div>
              </li>
            `;
          })
          .join('');

        return (
          overview +
          `
            <div class="goal-state success">
              <strong>
                Có thể đạt ngưỡng GPA ${goalText}.
              </strong>

              <p>
                Bạn cần điểm trung bình cho ${data.remaining}
                tín chỉ còn lại khoảng
                <b>${fmt(data.requiredAverage, 3)}/4</b>
                trở lên.
              </p>
            </div>

            <h3>Gợi ý điểm cho các tín chỉ còn lại</h3>

            <ul class="goal-plans">
              ${suggestions}
            </ul>

            <p class="goal-mini">
              Các phương án ví dụ kết hợp A/A+ với B+, B, C+, C,
              D+ hoặc D. Chỉ hiện phương án đạt ngưỡng GPA mục tiêu;
              nếu không thấy D thì theo dữ liệu đã nhập, phương án
              A/D không đủ điểm hoặc không có tín chỉ D.
              A và A+ đều tính 4,0.
            </p>
          ` +
          assumptions
        );
      }

      let improvementHtml = '';

      if (data.improvements.length) {
        const rows = data.improvements
          .map(row => {
            const warning =
              row.count >= 7
                ? 'Từ 7 tín chỉ: cần lưu ý nguy cơ hạ hạng'
                : 'Chưa xét các tín chỉ học lại trước đó';

            return `
              <li>
                <span>
                  Cải thiện từ ${row.from} lên ${row.to}
                </span>

                <div>
                  <strong>${row.count} tín chỉ</strong>
                  <small>
                    GPA dự kiến: ${fmt(row.finalGpa, 2)}
                    · ${warning}
                  </small>
                </div>
              </li>
            `;
          })
          .join('');

        improvementHtml = `
          <h3>Thử các phương án cải thiện giả định</h3>

          <p class="goal-mini">
            Giả sử tất cả ${data.remaining} tín chỉ còn lại đạt A/A+,
            GPA có thể tăng thêm nếu bạn có đủ các tín chỉ sau để học
            cải thiện và điểm mới được tính thay điểm cũ:
          </p>

          <ul class="goal-plans">
            ${rows}
          </ul>
        `;
      } else {
        improvementHtml = `
          <p>
            Chưa thể đưa ra phương án cải thiện phù hợp chỉ với
            hai thông tin đã nhập. Cần kiểm tra bảng điểm để biết
            có những môn nào có thể cải thiện.
          </p>
        `;
      }

      return (
        overview +
        `
          <div class="goal-state warning">
            <strong>
              Chưa đủ ngưỡng GPA ${goalText} nếu chỉ học các môn còn lại.
            </strong>

            <p>
              Kể cả khi các tín chỉ còn lại đều đạt A/A+,
              GPA dự kiến tối đa là
              <b>${fmt(data.maxGpa, 3)}</b>.
            </p>
          </div>
        ` +
        improvementHtml +
        `
          <p class="goal-result-note">
            <strong>Lưu ý về học lại:</strong>
            Các con số trên chỉ là tình huống giả định, không khẳng định
            bạn có đủ môn hoặc tín chỉ cần cải thiện. Theo quy định 1586,
            tổng tín chỉ học lại từ 7 trở lên có thể làm hạ một bậc hạng
            Giỏi/Xuất sắc; cần cộng cả các tín chỉ học lại trước đó
            và xác nhận cách áp dụng với Trường.
          </p>
        ` +
        assumptions
      );
    }

    function init(doc) {
      const form = doc.getElementById('goal-form');

      if (!form) return;

      const credits = doc.getElementById('goal-credits');
      const gpa = doc.getElementById('goal-gpa');
      const target = doc.getElementById('goal-target');
      const error = doc.getElementById('goal-error');
      const result = doc.getElementById('goal-result');

      form.addEventListener('submit', function (event) {
        event.preventDefault();

        const data = calculate(
          credits.value,
          gpa.value,
          target.value
        );

        if (data.error) {
          result.hidden = true;
          result.innerHTML = '';
          error.hidden = false;
          error.textContent = data.error;
          return;
        }

        error.hidden = true;
        error.textContent = '';
        result.innerHTML = render(data);
        result.hidden = false;
      });

      form.addEventListener('input', function () {
        result.hidden = true;
        error.hidden = true;
      });
    }

    return {
      calculate,
      render,
      init
    };
  }
);