// Playwright test input only. Never included in the published site.
row => {
  const unit = document.querySelector(`#unit-${row.id}`);
  const visible = element => !!element.getClientRects().length;
  const assert = (ok, message) => {if (!ok) throw Error(`${row.id}: ${message}`)};
  function open(mode) {
    unit.querySelector(`.${mode}-tab`).click();
    const panel = unit.querySelector(`.${mode}`);
    assert(visible(panel), `missing ${mode}`);
    return panel;
  }
  function scored(mode) {
    return getComputedStyle(document.querySelector(`.score-${mode}-${row.id}`)).counterIncrement !== 'none';
  }
  for (const mode of ['fill', 'predict']) {
    const form = open(mode);
    assert(!scored(mode), 'premature credit');
    for (const index of [2, 1, 0]) {
      const option = form.querySelector(`[value="${index}"]`);
      option.click();
      const replies = [...form.querySelectorAll('.reply')].filter(visible);
      assert(replies.length === 1 && replies[0].classList.contains('opt'+index), 'incorrect feedback');
      const code = form.querySelector('.source').innerText;
      const token = row.choices[index] === '~' ? '' : row.choices[index];
      const wanted = mode === 'fill' ? row.gap.replace('«»', ()=>token) : row.code;
      assert(code === wanted, `${mode} program mismatch ${index}: ${code}`);
      assert(scored(mode) === (index===0), 'incorrect credit');
      if (index && mode === 'fill') {
        assert(replies[0].innerText.includes(row.mistakes[index-1]), 'missing explanation');
        assert(replies[0].querySelector('pre').textContent === row.outcomes[index], 'wrong outcome');
      }
    }
    form.querySelector('summary').click();
    assert(visible(form.querySelector('.trace')), 'hidden trace');
  }
  const review = open('review');
  const grade = review.querySelector('.grade input');
  const checks = [...review.querySelectorAll('.fact input')];
  assert(!visible(review.querySelector('.verdict')), 'early reveal');
  grade.click();
  const key = row.claims.reduce((mask,c,i)=>mask + (c[1]?1<<i:0),0);
  for (const mask of [0,1,2,3,4,5,6,7,key]) {
    checks.forEach((box,i)=>{if(box.checked!==Boolean(mask & (1<<i))) box.click()});
    assert(visible(review.querySelector('.pass')) === (mask===key), 'checkbox grading');
    assert(scored('review') === (mask===key), 'checkbox score');
    assert([...review.querySelectorAll('.reason')].every(visible), 'missing reasoning');
  }
  const study = open('study');
  assert(study.querySelector('.original .source').innerText===row.code, 'original');
  study.querySelector('.toggle input').click();
  assert(study.querySelector('.edited .source').innerText===row.edited, 'edit');
  assert(study.querySelector('.edited .result pre').innerText===row.result, 'edit output');
}
