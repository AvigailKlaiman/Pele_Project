//@ts-check

class EntityBuilderService {
  buildProductListItemFromPricelistItem(item) {
    const details = item.productDetails;
    return {
      itemId: item.itemId,
      productId: item.productId,
      productUrl: item.productUrl,
      price: item.price,
      currencyIsoCode: item.currencyIsoCode,
      minQuantity: item.minQuantity,
      description: details.description,
      name: details.name,
      filePath: details.filePath,
      imgUrl: item.imgUrl,
      unitOfMeasure: details.unitOfMeasure
    };
  }
}

export const entityBuilderService = new EntityBuilderService();