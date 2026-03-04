SELECT 
LEFT(Visit.VisitCode,3) area_code, 
Customer.CustomerCode customer_code, 
Users.dbo.ShiftString(CONCAT(Users.dbo.ReverseString(substring(Customer.CustomerCode,1,2)), substring(Customer.CustomerCode,3,2), Users.dbo.ReverseString(substring(Customer.CustomerCode,5,2)), Users.dbo.ReverseString(substring(Customer.CustomerCode,7,2)), Users.dbo.ReverseString(substring(Customer.CustomerCode,9,2)))) AS partner_customer_code,
Customer.CustomerName customer_name
FROM Subject with (nolock)
INNER JOIN Answer with (nolock) ON Subject.SubjectId = Answer.Answer_SubjectId 
INNER JOIN Question with (nolock) ON Answer.Answer_QuestionId = Question.QuestionId 
INNER JOIN VisitActivity with (nolock) ON Answer.Answer_VisitActivityId = VisitActivity.VisitActivityId 
INNER JOIN Visit with (nolock) ON VisitActivity.VisitActivity_VisitId = Visit.VisitId 
INNER JOIN Customer WITH (NOLOCK) ON Visit.Visit_CustomerId = Customer.CustomerId
where  Answer.AnswerValue ='1' AND questioncode='POABV1' AND answermoddate>='2024/10/11'

--area_code, customer_code, partner_customer_code, customer_name