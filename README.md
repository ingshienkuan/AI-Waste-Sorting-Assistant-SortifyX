# SortifyX

An Android app that tells you what kind of waste you're holding and which bin it goes in. You take a photo, a YOLOv8 model on the backend picks one of seven classes, and the app shows disposal tips. Scans earn points, points unlock badges, and points can be redeemed for rewards.

Built as my final year project (FYP2) at Multimedia University, Faculty of Information Science and Technology. Supervisor: Dr. Chong Siew Chin.

One thing to know up front: classification is on demand, not real-time. The camera preview is live, but nothing goes to the model until you tap the capture button.

## What's in it

- Seven classes: plastic, metal, glass, paper, cardboard, organic, non-recyclable
- Camera capture (flash toggle, front/back switch) or pick a photo from the gallery
- Disposal tips and bin colour for each class: blue for recyclables, green for organic, black for non-recyclable
- Points per scan (3 to 15 depending on the class), badges, and a rewards page. Rewards are RM5 Touch n Go, RM10 Grab, RM20 Shopee, a water bottle, a tote bag and a tree planted on your behalf
- Scan history and points history
- Separate admin login with a dashboard, user list, per-user details and settings
- JWT auth. Registering sends you back to the login screen rather than logging you in automatically

## How a scan works

1. The app uploads the photo to `POST /api/scan/classify` with a `source` field, either `camera` or `gallery`.
2. For camera shots the backend crops the centre square (60% of the shorter side), which is roughly what was inside the green frame on screen. Gallery photos are used as they are.
3. YOLOv8 runs on the result (default confidence threshold 0.25) and the most confident box decides the class.
4. The backend saves the scan, adds the points, checks for new badges and sends back the result with the disposal tips.

## Stack

- Flutter for the app (`camera`, `image_picker`, `http`, `shared_preferences`, `permission_handler`, `google_fonts`)
- Flask and SQLAlchemy for the API, SQLite for storage
- Flask-JWT-Extended for auth
- Ultralytics YOLOv8 on PyTorch for detection, Pillow for the crop

## The model

The training set is three sources merged into one YOLO-format dataset:

- TrashNet, the object-detection version on Roboflow Universe (cardboard, glass, metal, paper, plastic, trash). Its `trash` class became `non_recyclable`.
- An organic waste set from Roboflow Universe, 974 images, one class.
- 105 photos I took on a Galaxy A73 5G and labelled myself on Roboflow.

That comes to roughly 7,100 images (about 6,050 train, 710 valid, 370 test). Sources and licences are under Credits.

Class IDs are `0 plastic, 1 metal, 2 glass, 3 paper, 4 cardboard, 5 organic, 6 non_recyclable`. The label map in `ml_model/waste_classifier.py` has to match that order exactly. If it doesn't, nothing crashes, everything just comes back with the wrong name.

The final model is YOLOv8s, up to 150 epochs at 640px, batch 16, trained on a free Colab T4 with heavier augmentation than the defaults (HSV shifts, rotation, shear, perspective, mixup, copy-paste, random erasing).

### Results

These are from my first training run (YOLOv8n, before my own photos were added), on a validation set of 692 images:

| Class | mAP50 |
|---|---|
| metal | 0.983 |
| paper | 0.977 |
| cardboard | 0.959 |
| glass | 0.956 |
| plastic | 0.937 |
| non_recyclable | 0.820 |
| organic | 0.544 |
| **all** | **0.882** |

Overall precision 0.84, recall 0.847, mAP50-95 0.724.

<!-- TODO: add per-class mAP50 for the final YOLOv8s run here -->

Validation images come from the same sources as the training images, mostly studio shots. On a phone camera in an ordinary room the model does noticeably worse, and organic suffers most. Closing that gap is what I'd work on next.

## Running it

You need Python 3.10+, Flutter, and an Android phone or emulator.

### Backend

```bash
cd sortifyx_backend
pip install -r requirements.txt
python app.py
```

It starts on `0.0.0.0:5000`. The first run creates the SQLite database and a default admin account: `admin@sortifyx.com` / `admin123`. Change that before this goes anywhere public.

Put the trained weights at `models/waste_yolov8.pt`. Without that file the backend falls back to simulation mode and returns random labels (marked `simulated: true`, and the app shows "(simulated)"). That's handy for working on the UI, but it isn't a classifier.

A Postman collection (`postman_collection.json`) is in the backend folder.

### App

```bash
cd sortifyx_app
flutter pub get
flutter run --dart-define=API_BASE_URL=http://<pc-ip>:5000/api
```

- Android emulator: use `http://10.0.2.2:5000/api`
- Physical phone: same Wi-Fi as the PC, and use the PC's LAN IP from `ipconfig`. If the app times out, Windows Firewall blocking Python is the usual cause.

The URL is read from `lib/config/app_config.dart` through `--dart-define`, so it's baked in at build time. A new IP means a new run or a new build.

To build an APK:

```bash
flutter build apk --release --dart-define=API_BASE_URL=http://<pc-ip>:5000/api
```

The APK still needs the backend reachable at that address.

## Retraining

- `scripts/merge_datasets.py` merges the Roboflow exports and remaps the class IDs. Edit the two paths at the top first. The merged dataset isn't in this repo (over 14,000 files), so re-download the exports linked under Credits.
- `SortifyX_YOLOv8_Training.ipynb` is the Colab notebook. Zip the merged `dataset/` folder, put it on Drive and switch the runtime to a T4. Point `project=` at a Drive folder so checkpoints survive a runtime cut-off, then resume from `last.pt`.
- `train_model.py` does the same thing locally. On CPU mine stalled at epoch 30 after about 15 hours, so don't.

Two things that cost me time:

1. Roboflow exports class names alphabetically, which scrambles the IDs. I named the classes `0_plastic`, `1_metal` and so on while annotating so the sort order matched, then stripped the prefixes from `data.yaml`. The label files only contain numbers, so only the yaml needs fixing.
2. `Compress-Archive` on Windows puts backslashes in the zip entry names, and on Colab you end up with files literally called `dataset\data.yaml`. Extract with a small loop that does `member.replace('\\', '/')` on each entry, otherwise Colab can't find `valid/images`.

## Limitations

- Organic is the weakest class by a distance.
- Real phone photos do worse than the validation numbers suggest. The training data is mostly studio shots, and my 105 photos only narrow that gap a little.
- The model runs on the backend, so the phone needs a connection to it. There's no on-device inference.
- SQLite is fine for a demo, not for lots of concurrent users.
- Only tested on Android (Galaxy A73 5G and the emulator).

## Repo layout

```
sortifyx_backend/
  app.py                    Flask entry point
  database.py               SQLAlchemy models and seed data
  routes/                   auth, scan, rewards, badges, admin
  ml_model/                 YOLOv8 wrapper with simulation fallback
  scripts/merge_datasets.py
  train_model.py
  models/                   waste_yolov8.pt goes here

sortifyx_app/lib/
  main.dart                 routes and theme
  config/app_config.dart    API base URL
  theme/app_theme.dart      colours, fonts, shadows
  services/api_service.dart
  screens/                  user screens, admin/ for the admin side
  widgets/  utils/  models/
```

## Credits

Datasets, both CC BY 4.0 on Roboflow Universe:

- TrashNet, object-detection version: [polygence-project](https://universe.roboflow.com/polygence-project/trashnet-a-set-of-annotated-images-of-trash-that-can-be-used-for-object-detection/dataset/20), version 20
- Organic waste: [cdsaml-9uriy / organic-nau36](https://universe.roboflow.com/cdsaml-9uriy/organic-nau36/dataset/1), version 1
- My own 105 photos, labelled on Roboflow

Detection model: YOLOv8 by [Ultralytics](https://github.com/ultralytics/ultralytics).

Built by Kuan Ing Shien, FYP2, Multimedia University, 2026.
