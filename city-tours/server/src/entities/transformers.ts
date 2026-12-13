// MySQL отдаёт DECIMAL строкой ("800.00"). Превращаем её в число.
export const decimalToNumber = {
  to: (value: number) => value,
  from: (value: string | null) => (value === null ? null : parseFloat(value)),
};
