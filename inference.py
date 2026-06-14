import sys
import json
import urllib.request
import torch
from torchvision import transforms
from PIL import Image

def load_labels():
    """Завантажує назви класів ImageNet."""
    url = "https://raw.githubusercontent.com/anishathalye/imagenet-simple-labels/master/imagenet-simple-labels.json"
    try:
        with urllib.request.urlopen(url) as response:
            labels = json.loads(response.read().decode())
        return labels
    except Exception as e:
        print(f"Помилка завантаження класів: {e}")
        # Повертаємо заглушки, якщо немає інтернету
        return [f"Class {i}" for i in range(1000)]

def predict(image_path, model_path="model.pt"):
    try:
        # 1. Завантаження моделі TorchScript
        model = torch.jit.load(model_path)
        model.eval()

        # 2. Підготовка зображення
        image = Image.open(image_path).convert('RGB')
        
        # Стандартні трансформації для ImageNet
        preprocess = transforms.Compose([
            transforms.Resize(256),
            transforms.CenterCrop(224),
            transforms.ToTensor(),
            transforms.Normalize(mean=[0.485, 0.456, 0.406], std=[0.229, 0.224, 0.225]),
        ])
        
        input_tensor = preprocess(image)
        input_batch = input_tensor.unsqueeze(0) # Додаємо вимір батчу

        # 3. Виконання інференсу
        with torch.no_grad():
            output = model(input_batch)

        # 4. Обробка результатів (Top-3)
        probabilities = torch.nn.functional.softmax(output[0], dim=0)
        top3_prob, top3_catid = torch.topk(probabilities, 3)

        labels = load_labels()
        
        print(f"--- Результати для {image_path} ---")
        for i in range(top3_prob.size(0)):
            score = top3_prob[i].item() * 100
            class_name = labels[top3_catid[i]]
            print(f"{i+1}. {class_name} ({score:.2f}%)")

    except Exception as e:
        print(f"Помилка під час інференсу: {e}")

if __name__ == "__main__":
    if len(sys.argv) < 2:
        print("Використання: python inference.py <шлях_до_зображення>")
        sys.exit(1)
    
    img_path = sys.argv[1]
    predict(img_path)