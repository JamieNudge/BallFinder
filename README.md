# Ball Finder 🎾

**Find your dog's lost ball using real-time camera detection + Custom ML Training!**

## Features:
- ✅ Real-time camera feed
- ✅ **Custom ML training** - Train on YOUR specific ball!
- ✅ Automatic ball detection using Vision framework
- ✅ Green bounding boxes around detected balls
- ✅ Haptic feedback when ball is found
- ✅ Confidence percentage display
- ✅ Ball counter
- ✅ Two detection modes: Generic circles OR Custom trained model

---

## Setup Instructions:

### 1. Add Camera Permission
In Xcode:
1. Select the **Ball Finder** project in the navigator
2. Select the **Ball Finder** target
3. Go to **Info** tab
4. Click the **+** button under "Custom iOS Target Properties"
5. Add: `Privacy - Camera Usage Description`
6. Value: `Ball Finder needs camera access to help you find your dog's lost ball`

### 2. Build & Run
- Connect your iPhone
- Select your device as the target
- Press `Cmd+R` to build and run

---

## How to Use:

### Option 1: Generic Detection (Works Immediately)
1. **Grant Camera Permission** when prompted
2. **Tap "Start Scanning"** on Scan tab
3. **Point camera at the ground** where you think the ball might be
4. **Watch for green circles** around detected balls
5. **Phone will vibrate** when a ball is detected
6. **Walk towards the highlighted ball!**

### Option 2: Custom ML Training (More Accurate + Cumulative!)
1. **Go to "Train" tab**
2. **Take 10+ photos of ANY ball** (tennis, rubber, soccer, etc.)
3. **Take 10+ photos of grass/ground WITHOUT balls**
4. **Tap "Train Model"** and wait ~30 seconds
5. **Go back to "Scan" tab** - now it knows those balls!
6. **Keep adding more balls over time** - model learns them ALL!
7. **Much more accurate** - won't confuse with other round objects

### Cumulative Learning:
- ✅ Train with Tennis Ball → Model knows tennis balls
- ✅ Add photos of Rubber Ball → Re-train → Model knows BOTH
- ✅ Add photos of Soccer Ball → Re-train → Model knows ALL THREE
- ✅ Ball gets worn/dirty? Add new photos → Model adapts!
- ✅ **The more you train, the smarter it gets!** 🧠

---

## How It Works:

### Vision Framework:
- Uses `VNDetectContoursRequest` to find circular objects
- Filters by aspect ratio (0.7-1.3) to identify ball-shaped objects
- Filters by size to ignore very small/large objects
- Real-time processing at camera frame rate

### Detection Criteria:
- **Shape:** Roughly circular (aspect ratio close to 1:1)
- **Size:** Between 5% and 50% of screen width
- **Confidence:** Vision framework confidence score

---

## Tips for Best Results:

✅ **Good lighting** - Daylight works best
✅ **Contrasting colors** - Bright ball on dark grass
✅ **Move slowly** - Give the camera time to process
✅ **Point down** - Aim camera at ground level
✅ **Clean lens** - Wipe camera lens for clarity

❌ **Avoid:**
- Very dark/shadowy areas
- Ball same color as grass
- Moving camera too quickly
- Too far away from ball

---

## Troubleshooting:

**"No balls detected":**
- Check lighting conditions
- Move closer to the ball
- Ensure ball is in frame
- Try different angles

**"Too many false positives":**
- Adjust detection sensitivity in code
- Filter by color (future feature)
- Use in less cluttered areas

---

## ML Training Details:

### What Happens During Training:
1. **CreateML** builds a custom image classifier
2. Uses **ScenePrint** feature extractor (Apple's pre-trained model)
3. **25 iterations** with data augmentation (crop, blur, rotate, flip)
4. Trains in **~30 seconds** on device
5. Model saved permanently - works offline!
6. **CUMULATIVE** - Trains on ALL photos you've ever added!

### Training Tips - ANGLES MATTER! 📐

**For Ball Photos:**
✅ **All angles** - Top, side, bottom, diagonal (imagine you're orbiting the ball)
✅ **🌿 PARTIALLY HIDDEN** - Half in grass, behind leaves, in shadows (MOST IMPORTANT!)
✅ **Only part visible** - Just a curve showing, mostly buried, edge peeking out
✅ **Different distances** - Close-up (fills screen) and far away (small in frame)
✅ **Different lighting** - Sunny, shady, cloudy, morning, evening
✅ **Different backgrounds** - Short grass, long grass, dirt, concrete, leaves
✅ **Different conditions** - Dry, wet, muddy, clean, worn
✅ **Multiple balls** - Add different ball types over time
✅ **Quality** - Clear, focused photos (but variety > perfection)

**Why Partially Hidden Photos Are CRITICAL:**
- 🎯 Lost balls are NEVER sitting in plain sight
- 🌿 They're always half-buried, in long grass, under leaves
- 👁️ Model needs to recognize "that curve = ball" not just "full circle = ball"
- 🐕 Your dog can't find them because they blend in - teach the AI what to look for!
- 📸 Take 5-10 photos of PARTIALLY hidden balls - this is the secret sauce!

**For Background Photos:**
✅ **Just ground** - NO balls visible
✅ **Different grass types** - Short, long, patchy, different colors
✅ **Include distractions** - Leaves, sticks, shadows, rocks
✅ **Same lighting variety** - Teach it what "not a ball" looks like in all conditions

**Why Angles Matter:**
- Ball on ground looks different from ball in grass
- Top view vs side view = completely different shapes
- Shadows change appearance dramatically
- Model needs to recognize "ball-ness" from ANY perspective

**The "Lost Ball" Training Strategy:**
1. **Find a ball in the park** (yours or someone else's lost one)
2. **Take 3 photos** - Full view from different angles
3. **Push it half into grass** - Take 3 photos partially hidden
4. **Cover with leaves** - Take 2 photos barely visible
5. **Move to different spot** - Repeat!
6. **This teaches the AI:** "Even when I can only see a curve or edge, that's still a ball!"

**Real-World Example:**
- Your dog's ball rolls into long grass
- Only 1/4 of it is visible - just a yellow curve
- Generic detector: ❌ "Not a circle, not a ball"
- YOUR trained model: ✅ "That curve matches ball patterns I've learned!"
- **You find the ball, dog is happy!** 🐕🎾

### How Cumulative Learning Works:
- **All photos are saved** - Never deleted unless you choose
- **Each training session** uses ALL accumulated photos
- **Add 10 tennis ball photos** → Train → Knows tennis balls
- **Add 10 rubber ball photos** → Re-train → Knows BOTH types
- **Ball gets worn?** → Add new photos → Re-train → Adapts!
- **The model gets smarter with every training session** 🧠

### Why This Is Better:
- **Handles variation** - New ball, old ball, wet ball, muddy ball
- **Multiple ball types** - Works with all your dog's balls
- **Adapts over time** - Ball changes appearance? Just add more photos!
- **Real-world accuracy** - Learns what YOUR balls look like in YOUR park

---

## Future Enhancements:

- 📏 Distance estimation
- 🧭 Direction arrows
- 📸 Photo capture when ball is found
- 🗺️ Mark ball location on map
- 🔊 Audio cues ("warmer/colder")
- 🔄 Transfer learning from multiple balls
- ☁️ Cloud model sharing (train once, use on all devices)

---

**Ready to find some balls with AI!** 🐕🎾🧠

