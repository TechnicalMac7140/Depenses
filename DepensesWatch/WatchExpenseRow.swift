import SwiftUI

struct WatchExpenseRow: View {
    let expense: Expense
    let currencyCode: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: expense.category.symbol)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 26, height: 26)
                .background(expense.category.color, in: Circle())

            VStack(alignment: .leading, spacing: 1) {
                Text(expense.title)
                    .font(.footnote.weight(.medium))
                    .lineLimit(1)
                Text(expense.date.formatted(.dateTime.day().month(.abbreviated).locale(Money.locale)))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 4)

            Text("-" + Money.string(from: expense.amount, code: currencyCode))
                .font(.footnote.weight(.semibold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
    }
}
