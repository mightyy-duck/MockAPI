import { faker } from "@faker-js/faker";

export const MockService = {
    /**
     * Generates systematic enterprise-grade mock data
     */
    generateData: () => {
        const mockObject: Record<string, any> = {};

        for (let i = 0; i < 60; i++) {
            /**
             * Generating keys with 10+ characters. 
             * Using snake_case or camelCase styles common in professional APIs.
             */
            const key = `${faker.commerce.productAdjective()}_${faker.string.alphanumeric(12)}`;

            // Variant value types using Faker's robust modules
            const valueGenerators = [
                () => faker.person.fullName(),
                () => faker.number.int({ max: 100000 }),
                () => faker.datatype.boolean(),
                () => faker.date.anytime().toISOString(),
                () => faker.finance.iban(),
                () => ({
                    id: faker.string.uuid(),
                    status: faker.helpers.arrayElement(["pending", "verified", "flagged"]),
                    score: faker.number.float({ min: 0, max: 1, fractionDigits: 2 })
                }),
                () => faker.helpers.multiple(() => faker.commerce.product(), { count: 3 })
            ];

            mockObject[key] = faker.helpers.arrayElement(valueGenerators)();
        }

        return mockObject;
    },

    /**
     * Logic for the connection 🟠 Simulate connection delay (3000ms - 4000ms)
     */
    simulateDelay: async () => {
        const ms = faker.number.int({ min: 3000, max: 4000 });
        await new Promise((resolve) => setTimeout(resolve, ms));
        return ms;
    }
};