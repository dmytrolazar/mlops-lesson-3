import torch
import torchvision.models as models

def export_model():
    print("Завантаження попередньо навченої моделі MobileNetV2...")
    # Використовуємо MobileNetV2, оскільки вона легка та швидка
    model = models.mobilenet_v2(weights=models.MobileNet_V2_Weights.IMAGENET1K_V1)
    model.eval() # Переводимо модель у режим інференсу

    print("Створення тестового тензора...")
    # Стандартний розмір входу для ImageNet моделей (1 batch, 3 канали, 224x224 пікселі)
    example_input = torch.rand(1, 3, 224, 224)

    print("Конвертація моделі у формат TorchScript (Tracing)...")
    traced_model = torch.jit.trace(model, example_input)

    save_path = "model.pt"
    traced_model.save(save_path)
    print(f"Модель успішно збережена як {save_path}")

if __name__ == "__main__":
    export_model()