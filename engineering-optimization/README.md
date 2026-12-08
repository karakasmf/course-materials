# Optimization in Engineering

- **Turkish title:** Mühendislikte Optimizasyon
- **Department:** Electrical and Electronics Engineering, Erzincan Binali Yıldırım University
- **Instructor:** Dr. Mehmet Fatih Karakaş

Slides are in Turkish.

## Lectures

| Week | Topic | Turkish | Slides |
|---|---|---|---|
| 01 | Introduction to optimization | Optimizasyona Giriş | [Hafta_01_Optimizasyona_Giris.pptx](slides/Hafta_01_Optimizasyona_Giris.pptx) |
| 02 | Classification of optimization problems | Sınıflandırma | [Hafta_02_Siniflandirma.pptx](slides/Hafta_02_Siniflandirma.pptx) |
| 03 | The simplex method | Simpleks Yöntemi | [Hafta_03_Simpleks_Yontemi.pptx](slides/Hafta_03_Simpleks_Yontemi.pptx) |
| 04 | Simplex method: worked problems | Simpleks Problem Çözümleri | [Hafta_04_Simpleks_Problem_Cozumleri.pptx](slides/Hafta_04_Simpleks_Problem_Cozumleri.pptx) |
| 05 | Gradient descent and Newton's method | Gradyan İnişi ve Newton | [Hafta_05_Gradyan_Inisi_ve_Newton.pptx](slides/Hafta_05_Gradyan_Inisi_ve_Newton.pptx) |
| 06 | Gradient and Newton: worked examples | Gradyan–Newton Örnek Çözümleri | [Hafta_06_Gradyan_Newton_Ornek_Cozumleri.pptx](slides/Hafta_06_Gradyan_Newton_Ornek_Cozumleri.pptx) |
| 07 | Midterm: scope, sample exam and solutions | Vize Sınavı | [Hafta_07_Vize_Sinavi.pptx](slides/Hafta_07_Vize_Sinavi.pptx) |
| 08 | Introduction to heuristics and metaheuristics | Sezgisel ve Metasezgisel Yöntemlere Giriş | [Hafta_08_Sezgisel_Metasezgisel_Giris.pptx](slides/Hafta_08_Sezgisel_Metasezgisel_Giris.pptx) |
| 09 | Tabu search and simulated annealing | Tabu Arama ve Benzetimli Tavlama | [Hafta_09_Tabu_ve_Benzetimli_Tavlama.pptx](slides/Hafta_09_Tabu_ve_Benzetimli_Tavlama.pptx) |
| 10 | Genetic algorithm | Genetik Algoritma | [Hafta_10_Genetik_Algoritma.pptx](slides/Hafta_10_Genetik_Algoritma.pptx) |
| 11 | Particle swarm optimization | Parçacık Sürü Optimizasyonu | [Hafta_11_PSO.pptx](slides/Hafta_11_PSO.pptx) |
| 12 | Multi-objective optimization | Çok Amaçlı Optimizasyon | [Hafta_12_Cok_Amacli_Optimizasyon.pptx](slides/Hafta_12_Cok_Amacli_Optimizasyon.pptx) |
| 13 | Final exam: scope, sample exam and solutions | Sınav | [Hafta_13_Sinav.pptx](slides/Hafta_13_Sinav.pptx) |

## MATLAB examples

The `code` folder holds the MATLAB scripts behind the numerical examples and
figures of the slides. File names start with the week they belong to
(`hafta05_...` = week 5). Shared functions (test functions, simplex, golden
section, simple GA, PSO, SA and NSGA-II implementations, PID cost) are in
`code/ortak`.

```matlab
cd code
hepsi_calistir                 % runs the examples, logs to code/loglar/
hepsi_calistir({'hafta11_pso_rastrigin_ornek'})   % a single example
```

Figures are written to `sekiller/` next to the `code` folder. Some examples use
the Optimization Toolbox (`linprog`, `fminunc`) and the Global Optimization
Toolbox.
