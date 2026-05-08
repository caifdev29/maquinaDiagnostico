window.onload = function () {
  console.log(validateEntry());
}

document.getElementById('symptomForm').addEventListener('submit', function (e) {

  e.preventDefault();
  const syntoms = [];
  listlength = document.querySelectorAll('input[type="checkbox"]').length;

  for (let i = 1; i <= listlength; i++) {
    const checkbox = document.getElementById(`symptom${i}`);

    if (checkbox.checked) {
      syntoms.push(checkbox.value);
    }
  }
  diagnose(syntoms).then(diseaseData => diagnosisText(diseaseData));

});

function validateEntry(e) {
  fetch('http://localhost:8080/saludo')
    .then(res => res.text()) // Convertimos el stream a texto
    .catch(err => console.error(err));
}

async function diagnose(syntomsArray) {
  const datos = { syntoms: syntomsArray };

  const res = await fetch('http://localhost:8080/diagnosticar', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(datos)
  })
    .then(res => res.json()) // Convertimos el stream a un objeto JSON
    .then(data => {return data}) // Devolvemos el objeto completo para usarlo en diagnosisText
    .catch(err => console.error(err));

  return res;
}

function diagnosisText(diseaseData) {
  if (!diseaseData) { return; }
  document.getElementById('disease').innerText = `Enfermedad: ${diseaseData.enfermedad}`;
  document.getElementById('recomendations').innerText = `Recomendaciones: ${diseaseData.recomendaciones}`;
}