def handler(event, context):
    print("Morgan's Lambda function is running!")
    return {
        'statusCode': 200,
        'body': 'Hello from Morgan Lambda!'
    }