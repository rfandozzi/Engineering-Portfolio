# Engineering-Portfolio
This portfolio is dedicated to take a given problem, model it, analyze the results, validate it and explain the decision and assumptions made.


## HFSS Antenna Simulation
The goal of this project is to design and simulate a 2.45 GHz microstrip patch antenna for directional Wi-Fi applications using Ansys HFSS, exploring how antenna geometry affects impedance matching, resonance, and radiation characteristics.

Three distinct engineering skills are involved:
1) **Analytical antenna design:** Calculated initial patch dimensions using operating frequency, substrate thickness, and dielectric properties.
2) **Electromagnetic modeling:** Built an inset-fed microstrip patch antenna with an FR-4 substrate, ground plane, lumped port excitation, and radiation boundary in HFSS.
3) **Simulation and optimization:** Investigated how patch dimensions and feed geometry influence return loss, resonant frequency, input impedance, and radiation performance.

## ADS Microwave Filter Design
The goal of this project is to explore microwave filter design using lumped elements and ideal transmission lines in Keysight ADS, compe their frequency responses and investige how circuit structure affects filter behavior.

3 distinct engineering skills are involved:
1) **Analytical filter synthesis:** Used Butterworth low-pass filter as a base, impedance and frequency scaling, and low-pass-to-band-pass transformations to design lumped-element filters
2) **Distributed circuit design:** Applied Richards transformations and the Kuroda identities to convert the lumped-element prototypes into transmission-line networks using open-circuited stubs and connecting ideal lines
3) **Simulation and response analysis:** Evaluated insertion loss and S-parameters in ADS, investigating an unexpected band-pass-like response in a transmission-line network originally designed as a low-pass filter


## Python LIBS Research with ML
The goal of this project is to predict the composition of rocks (SiO2, TiO2, Al2O3, Fe2O3, MgO, CaO, Na2O and K2O in wt%) from laser induced breakdown spectroscopy (LIBS) spectra collected in a lab under lunar conditions. The algorithm takes the wavelengths and intensities at each wavelength as an input and will output the wt% from a regression problem.

Four distinct skills are involved:
1) **Physics informed preprocessing:** Normalizing over each of the spectrometer ranges independently, and checking emission lines from the NIST atomic dataset to line up with measured peaks.
2) **Physically grounded dimensionality reduction:** Built wavelength masks for each element from the NIST spectra. One regression calibration trained for each oxide, used the spectra of the oxide on its own to mask the original data respectively. Then, tested to see if the restricted data holds accuracy
3) **Leakage free evaluation:** Several spectra of the same rocks exist in the dataset, grouping those repeated pellets so they don't show up in training and testing sets. Test set made up of compositions that mirror training set and held out until the end. Hyperparameter tuning completed on training data using random search and scoring the test set once with bootstrap confidence intervals.
4) **Model comparison with hyperparameter optimization:** Based on previous research informed the models used to test different parameters and dimensionality reduction techniques. Best performance found with GBR, kept PLS since that is industry standard. Tuned both with grouped cross validation.


## Fast React: FPGA Reaction Game — SystemVerilog

**Digital Logic | FPGA Development | Hardware Verification**

Designed and implemented a two-player reaction game on an UPduino FPGA using SystemVerilog and a TM1638 LED/button interface. Players compete through progressively faster rounds, with the first to five wins declared the winner.

Key engineering skills:
1)**Finite-state machine design:** Developed sequential game logic for round announcements, countdowns, LED movement, scoring, and game completion.
2)**Timing and digital control:** Used a 6 MHz FPGA clock, counters, and button-edge detection to coordinate gameplay and reaction timing.
3)**Hardware integration:** Connected the main game logic to the TM1638 display and button driver through a top-level SystemVerilog module.
4)**Simulation and debugging:** Developed testbenches and tested the implementation on physical hardware, including resolving simultaneous-button and scoring behavior.

---

## Additional Projects

Earlier coursework and exploratory engineering projects are available in the [Old projects](./Old%20projects/) folder.
