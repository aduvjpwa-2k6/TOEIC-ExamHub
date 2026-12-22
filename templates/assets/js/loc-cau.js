const searchQuestions = document.getElementById('question-search');
const skillFilter = searchQuestions.elements.ky_nang;
const partFilter = searchQuestions.elements.phan;

function filterParts() {
    const skill = skillFilter.value;
    for (const option of partFilter.options) {
        const hidden = Boolean(option.dataset.skill && skill !== '0' && option.dataset.skill !== skill);
        option.hidden = hidden;
        option.disabled = hidden;
    }
    if (partFilter.selectedOptions[0]?.disabled) partFilter.value = '0';
}

skillFilter.addEventListener('change', filterParts);
partFilter.addEventListener('change', () => {
    const skill = partFilter.selectedOptions[0]?.dataset.skill;
    if (skill) skillFilter.value = skill;
    filterParts();
});
filterParts();
